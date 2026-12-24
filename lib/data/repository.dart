import 'package:drift/drift.dart';
import 'package:uuid/uuid.dart';

import '../domain/amount.dart';
import '../domain/body.dart';
import '../domain/day.dart';
import '../domain/schedule.dart';
import '../domain/stock.dart';
import 'database.dart';

typedef Clock = DateTime Function();

/// What someone counted in a package. No amount: only the date is followed.
typedef PackageCount = ({double? amount, DoseUnit unit, Day? expires});

/// An absent amount means that it was not counted again.
typedef PackageEdit = ({Value<double?> amount, DoseUnit unit, Day? expires});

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

  /// Everything a report about one person needs.
  Future<
    ({
      List<Plan> plans,
      List<DoseLog> logs,
      Map<String, Medicine> medicines,
      List<Measurement> measurements,
    })
  >
  reportData(String memberId, Day from, Day to) => db.transaction(
    () async => (
      plans: await (db.select(
        db.plans,
      )..where((p) => p.deleted.not() & p.memberId.equals(memberId))).get(),
      logs:
          await (db.select(db.doseLogs)..where(
                (l) =>
                    l.deleted.not() &
                    l.memberId.equals(memberId) &
                    // Dates as text sort like dates.
                    l.day.isBetweenValues('$from', '$to'),
              ))
              .get(),
      // Also deleted ones, whose doses stay in the history.
      medicines: {for (final m in await db.select(db.medicines).get()) m.id: m},
      measurements: await (db.select(
        db.measurements,
      )..where((m) => m.deleted.not() & m.memberId.equals(memberId))).get(),
    ),
  );

  /// Names entered as the giver of a dose, without repeats.
  Future<List<String>> giverNames() async {
    final name = db.doseLogs.givenBy;
    final query = db.selectOnly(db.doseLogs, distinct: true)
      ..addColumns([name])
      ..where(db.doseLogs.deleted.not() & name.equals('').not());
    return [for (final row in await query.get()) row.read(name)!];
  }

  // Packages

  JoinedSelectStatement _packagesAndUse() {
    final p = db.packages;
    final l = db.doseLogs;
    return db.select(p).join([
      leftOuterJoin(
        l,
        l.medicineId.equalsExp(p.medicineId) &
            p.amount.isNotNull() &
            l.deleted.not() &
            l.status.equalsValue(DoseStatus.taken) &
            l.moment.isBiggerOrEqual(p.countedAt),
      ),
    ])..where(p.deleted.not());
  }

  Map<String, List<Box>> _boxes(List<TypedResult> rows) {
    final boxes = <String, Map<String, Box>>{};
    final doses = <String, Map<String, Taken>>{};
    for (final row in rows) {
      final p = row.readTable(db.packages);
      (boxes[p.medicineId] ??= {})[p.id] = Box(
        id: p.id,
        amount: p.amount,
        unit: p.unit,
        expires: p.expires,
        countedAt: p.countedAt,
      );
      if (row.readTableOrNull(db.doseLogs) case final l?) {
        (doses[p.medicineId] ??= {})[l.id] = (
          moment: l.moment,
          amount: l.amount.value,
          unit: l.unit,
        );
      }
    }
    return boxes.map(
      (id, found) =>
          MapEntry(id, leftIn(found.values, doses[id]?.values ?? const [])),
    );
  }

  /// What is left in each package, by the medicine's id.
  Stream<Map<String, List<Box>>> watchBoxes() =>
      _packagesAndUse().watch().map(_boxes);

  Future<Map<String, List<Box>>> boxes() async =>
      _boxes(await _packagesAndUse().get());

  /// Changes the packages of one medicine. A package left out stays as it is,
  /// so doses recorded meanwhile are not lost.
  Future<void> changePackages(
    String medicineId, {
    List<PackageCount> add = const [],
    Map<String, PackageEdit> edit = const {},
    Set<String> remove = const {},
  }) => db.transaction(() async {
    final left = (await boxes())[medicineId] ?? const [];
    final replaced =
        add.any((p) => p.amount != null) ||
        left.any((b) => (b.amount ?? 0) > 0 && !remove.contains(b.id));
    final gone = {
      ...remove,
      for (final b in left)
        if (b.empty && replaced && !edit.containsKey(b.id)) b.id,
    };
    if (edit.isNotEmpty || gone.isNotEmpty) {
      await _recount(medicineId, left, edit: edit, remove: gone);
    }
    for (final p in add) {
      await _savePackage(null, medicineId, p, clock());
    }
  });

  /// Stores what is left as the new count. Otherwise doses already taken from
  /// one package would move to another when that one changes.
  Future<void> _recount(
    String medicineId,
    List<Box> left, {
    Map<String, PackageEdit> edit = const {},
    Set<String> remove = const {},
  }) async {
    // Just after the doses that are already subtracted.
    final at = clock().add(const Duration(milliseconds: 1));
    for (final b in left) {
      if (remove.contains(b.id)) {
        await _delete(db.packages, 'id', b.id);
        continue;
      }
      final e = edit[b.id];
      await _savePackage(b.id, medicineId, (
        amount: e != null && e.amount.present ? e.amount.value : b.amount,
        unit: e?.unit ?? b.unit,
        expires: e == null ? b.expires : e.expires,
      ), at);
    }
  }

  Future<String> _savePackage(
    String? id,
    String medicineId,
    PackageCount p,
    DateTime countedAt,
  ) => _save(
    db.packages,
    id,
    (id, at) => PackagesCompanion.insert(
      id: id,
      updatedAt: at,
      updatedBy: deviceId,
      medicineId: medicineId,
      amount: Value(p.amount),
      unit: p.unit,
      expires: Value(p.expires),
      countedAt: countedAt,
    ),
  );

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
    final counted = {
      for (final p in await db.select(db.packages).get()) p.id: p.amount,
    };
    for (final MapEntry(key: medicineId, value: left)
        in (await boxes()).entries) {
      if (left.any((b) => b.amount != counted[b.id])) {
        await _recount(medicineId, left);
      }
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
    ),
  );

  /// Also removes its packages and plans. What was already taken stays in the history.
  Future<void> deleteMedicine(String id) => db.transaction(() async {
    await _delete(db.medicines, 'id', id);
    await _delete(db.packages, 'medicine_id', id);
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
