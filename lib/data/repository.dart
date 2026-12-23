import 'package:drift/drift.dart';
import 'package:uuid/uuid.dart';

import '../domain/amount.dart';
import '../domain/body.dart';
import '../domain/day.dart';
import '../domain/schedule.dart';
import '../domain/stock.dart';
import 'database.dart';

typedef Clock = DateTime Function();

const _uuid = Uuid();

String newId() => _uuid.v4();

/// The only way the rest of the app reads and changes household data.
class Repository {
  Repository(this.db, {required this.deviceId, this.clock = DateTime.now});

  final AppDatabase db;
  final String deviceId;
  final Clock clock;

  // Reading

  Stream<List<Member>> watchMembers() =>
      (db.select(db.members)
            ..where((m) => m.deleted.not())
            ..orderBy([(m) => OrderingTerm(expression: m.name.lower())]))
          .watch();

  Stream<List<Medicine>> watchMedicines() =>
      (db.select(db.medicines)
            ..where((m) => m.deleted.not())
            ..orderBy([(m) => OrderingTerm(expression: m.name.lower())]))
          .watch();

  /// Includes deleted entries, so that old records keep their name.
  Stream<Map<String, Medicine>> watchMedicineNames() => db
      .select(db.medicines)
      .watch()
      .map((all) => {for (final m in all) m.id: m});

  Future<Medicine> medicine(String id) =>
      (db.select(db.medicines)..where((m) => m.id.equals(id))).getSingle();

  Stream<List<Plan>> watchPlans() =>
      (db.select(db.plans)..where((p) => p.deleted.not())).watch();

  Stream<List<DoseLog>> watchLogsOn(Day day) =>
      (db.select(db.doseLogs)
            ..where((l) => l.deleted.not() & l.day.equalsValue(day))
            ..orderBy([(l) => OrderingTerm(expression: l.moment)]))
          .watch();

  /// Doses taken since [moment], newest first.
  Stream<List<DoseLog>> watchTakenSince(DateTime moment) =>
      (db.select(db.doseLogs)
            ..where(
              (l) =>
                  l.deleted.not() &
                  l.status.equalsValue(DoseStatus.taken) &
                  l.moment.isBiggerOrEqualValue(moment.millisecondsSinceEpoch),
            )
            ..orderBy([
              (l) =>
                  OrderingTerm(expression: l.moment, mode: OrderingMode.desc),
            ]))
          .watch();

  Stream<List<Measurement>> watchMeasurements(String memberId) =>
      (db.select(db.measurements)
            ..where((m) => m.deleted.not() & m.memberId.equals(memberId))
            ..orderBy([
              (m) =>
                  OrderingTerm(expression: m.moment, mode: OrderingMode.desc),
            ]))
          .watch();

  /// Names entered as the giver of a dose, without repeats.
  Future<List<String>> giverNames() async {
    final name = db.doseLogs.givenBy;
    final query = db.selectOnly(db.doseLogs, distinct: true)
      ..addColumns([name])
      ..where(db.doseLogs.deleted.not() & name.equals('').not());
    return [for (final row in await query.get()) row.read(name)!];
  }

  // Stock

  JoinedSelectStatement _stockAndUse() {
    final m = db.medicines;
    final l = db.doseLogs;
    return db.select(m).join([
      leftOuterJoin(
        l,
        l.medicineId.equalsExp(m.id) &
            l.deleted.not() &
            l.status.equalsValue(DoseStatus.taken) &
            l.moment.isBiggerOrEqual(m.stockAt),
      ),
    ])..where(m.deleted.not() & m.stock.isNotNull());
  }

  Map<String, Stock> _left(List<TypedResult> rows) {
    final left = <String, Stock>{};
    for (final row in rows) {
      final m = row.readTable(db.medicines);
      final log = row.readTableOrNull(db.doseLogs);
      final unit = m.stockUnit ?? m.defaultUnit;
      final used = log == null
          ? null
          : convertUnit(log.amount.value, log.unit, unit);
      final before = left[m.id]?.amount ?? m.stock!;
      left[m.id] = (amount: before - (used ?? 0), unit: unit);
    }
    return left.map(
      (id, s) => MapEntry(id, (
        // Hides rounding, such as 1 - 3 × ⅓, and never goes below nothing.
        amount: s.amount < 1e-6 ? 0 : (s.amount * 1e6).round() / 1e6,
        unit: s.unit,
      )),
    );
  }

  /// What is left of each medicine whose stock is followed, by its id.
  Stream<Map<String, Stock>> watchLeft() => _stockAndUse().watch().map(_left);

  Future<Map<String, Stock>> left() async => _left(await _stockAndUse().get());

  // Members

  Future<String> saveMember({
    String? id,
    required String name,
    Day? birthDate,
    Sex? sex,
    required int color,
    required Set<MeasurementType> tracked,
  }) => _save(
    db.members,
    id,
    (id, at) => MembersCompanion.insert(
      id: id,
      updatedAt: at,
      updatedBy: deviceId,
      name: name,
      birthDate: Value(birthDate),
      sex: Value(sex),
      color: color,
      tracked: tracked,
    ),
  );

  /// Also removes everything recorded for the member.
  Future<void> deleteMember(String id) => db.transaction(() async {
    // Their doses are about to go, but what they took does not come back.
    for (final MapEntry(key: medicineId, value: stock)
        in (await left()).entries) {
      final row = await medicine(medicineId);
      if (row.stock == stock.amount) continue;
      final now = clock();
      final at = now.millisecondsSinceEpoch;
      await (db.update(
        db.medicines,
      )..where((m) => m.id.equals(medicineId))).write(
        MedicinesCompanion(
          stock: Value(stock.amount),
          stockUnit: Value(stock.unit),
          // Just after the doses that are already subtracted.
          stockAt: Value(now.add(const Duration(milliseconds: 1))),
          updatedAt: Value(at > row.updatedAt ? at : row.updatedAt + 1),
          updatedBy: Value(deviceId),
        ),
      );
    }
    await _delete(db.members, 'id', id);
    for (final table in <TableInfo>[db.plans, db.doseLogs, db.measurements]) {
      await _delete(table, 'member_id', id);
    }
  });

  // Medicine bank

  Future<String> saveMedicine({
    String? id,
    required String name,
    required MedicineKind kind,
    String note = '',
    required Amount amount,
    required DoseUnit unit,
    bool onDemand = false,
    List<int> times = const [],
    // Left out means unchanged.
    Value<Stock?> stock = const Value.absent(),
    Value<Day?> expires = const Value.absent(),
  }) => _save(
    db.medicines,
    id,
    (id, at) => MedicinesCompanion.insert(
      id: id,
      updatedAt: at,
      updatedBy: deviceId,
      name: name,
      kind: kind,
      note: Value(note),
      defaultAmount: amount,
      defaultUnit: unit,
      defaultOnDemand: onDemand,
      defaultTimes: times,
      stock: stock.present ? Value(stock.value?.amount) : const Value.absent(),
      stockUnit: stock.present
          ? Value(stock.value?.unit)
          : const Value.absent(),
      stockAt: stock.present
          ? Value(stock.value == null ? null : clock())
          : const Value.absent(),
      expires: expires,
    ),
  );

  /// Also removes its plans. What was already taken stays in the history.
  Future<void> deleteMedicine(String id) => db.transaction(() async {
    await _delete(db.medicines, 'id', id);
    await _delete(db.plans, 'medicine_id', id);
  });

  // Plans

  Future<String> savePlan({
    String? id,
    required String memberId,
    required String medicineId,
    required Schedule schedule,
    Day? endDate,
  }) => _save(
    db.plans,
    id,
    (id, at) => PlansCompanion.insert(
      id: id,
      updatedAt: at,
      updatedBy: deviceId,
      memberId: memberId,
      medicineId: medicineId,
      schedule: schedule,
      endDate: Value(endDate),
    ),
  );

  Future<void> deletePlan(String id) => _delete(db.plans, 'id', id);

  // Doses

  /// Records a dose. For a slot that already has a record, replaces it.
  Future<String> recordDose({
    String? id,
    required Plan plan,
    String? slotId,
    required Day day,
    required DoseStatus status,
    required Amount amount,
    required DoseUnit unit,
    required DateTime moment,
    String givenBy = '',
    String note = '',
  }) => db.transaction(() async {
    var target = id;
    if (target == null && slotId != null) {
      final existing =
          await (db.select(db.doseLogs)
                ..where(
                  (l) =>
                      l.deleted.not() &
                      l.planId.equals(plan.id) &
                      l.slotId.equals(slotId) &
                      l.day.equalsValue(day),
                )
                ..limit(1))
              .getSingleOrNull();
      target = existing?.id;
    }
    return _save(
      db.doseLogs,
      target,
      (id, at) => DoseLogsCompanion.insert(
        id: id,
        updatedAt: at,
        updatedBy: deviceId,
        planId: plan.id,
        memberId: plan.memberId,
        medicineId: plan.medicineId,
        slotId: Value(slotId),
        day: day,
        status: status,
        amount: amount,
        unit: unit,
        moment: moment,
        givenBy: Value(givenBy),
        note: Value(note),
      ),
    );
  });

  Future<void> deleteDose(String id) => _delete(db.doseLogs, 'id', id);

  // Measurements

  Future<void> saveMeasurements(
    String memberId,
    Map<MeasurementType, double> values,
    DateTime moment,
  ) => db.transaction(() async {
    for (final MapEntry(key: type, :value) in values.entries) {
      await saveMeasurement(
        memberId: memberId,
        type: type,
        value: value,
        moment: moment,
      );
    }
  });

  Future<String> saveMeasurement({
    String? id,
    required String memberId,
    required MeasurementType type,
    required double value,
    required DateTime moment,
  }) => _save(
    db.measurements,
    id,
    (id, at) => MeasurementsCompanion.insert(
      id: id,
      updatedAt: at,
      updatedBy: deviceId,
      memberId: memberId,
      type: type,
      value: value,
      moment: moment,
    ),
  );

  Future<void> deleteMeasurement(String id) =>
      _delete(db.measurements, 'id', id);

  // Writing

  Future<String> _save<T extends Table, D>(
    TableInfo<T, D> table,
    String? id,
    Insertable<D> Function(String id, int updatedAt) build,
  ) => db.transaction(() async {
    final target = id ?? newId();
    var at = clock().millisecondsSinceEpoch;
    if (id != null) {
      // A device with a slow clock must still be able to change a newer row.
      final row = await db
          .customSelect(
            'SELECT updated_at FROM ${table.actualTableName} WHERE id = ?',
            variables: [Variable(id)],
          )
          .getSingleOrNull();
      final last = row?.data['updated_at'] as int? ?? 0;
      if (at <= last) at = last + 1;
    }
    await db.into(table).insertOnConflictUpdate(build(target, at));
    return target;
  });

  /// Marks rows as deleted, which other devices need to see.
  Future<void> _delete(TableInfo table, String column, String value) =>
      db.customUpdate(
        'UPDATE ${table.actualTableName} SET deleted = 1, '
        'updated_at = MAX(?, updated_at + 1), updated_by = ? '
        'WHERE $column = ? AND deleted = 0',
        variables: [
          Variable(clock().millisecondsSinceEpoch),
          Variable(deviceId),
          Variable(value),
        ],
        updates: {table},
      );
}
