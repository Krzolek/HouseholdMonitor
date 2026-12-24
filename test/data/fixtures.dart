import 'package:drift/drift.dart';
import 'package:drift/native.dart';
import 'package:household_monitor/data/database.dart';
import 'package:household_monitor/data/repository.dart';
import 'package:household_monitor/domain/amount.dart';
import 'package:household_monitor/domain/body.dart';
import 'package:household_monitor/domain/day.dart';
import 'package:household_monitor/domain/schedule.dart';

/// A household device with its own database and clock. All data is fictional.
class TestDevice {
  TestDevice(this.name, {DateTime? now})
    : now = now ?? DateTime(2026, 1, 10, 12) {
    // Each device has its own data, so several databases are intended.
    driftRuntimeOptions.dontWarnAboutMultipleDatabases = true;
    repo = Repository(db, deviceId: name, clock: () => this.now);
  }

  final String name;
  DateTime now;
  late final db = AppDatabase(
    DatabaseConnection(
      NativeDatabase.memory(),
      closeStreamsSynchronously: true,
    ),
  );
  late final Repository repo;

  Day get today => Day.of(now);

  // One-off reads. Under the simulated clock of widget tests, awaiting the
  // first event of a stream would block every later await.
  Future<List<Plan>> plans() =>
      (db.select(db.plans)..where((p) => p.deleted.not())).get();

  Future<List<String>> memberNames() async => [
    for (final m
        in await (db.select(db.members)
              ..where((m) => m.deleted.not())
              ..orderBy([(m) => OrderingTerm(expression: m.name)]))
            .get())
      m.name,
  ];

  Future<List<DoseLog>> logsToday() => (db.select(
    db.doseLogs,
  )..where((l) => l.deleted.not() & l.day.equalsValue(today))).get();

  Future<Member> member(String name, {Day? birth, Sex? sex}) async {
    final id = await repo.saveMember(
      name: name,
      birthDate: birth,
      sex: sex,
      color: 0,
      tracked: MeasurementType.defaults,
    );
    return (db.select(db.members)..where((m) => m.id.equals(id))).getSingle();
  }

  Future<Plan> plan(
    Member member,
    String medicine, {
    List<int> hours = const [8],
    bool onDemand = false,
    int? minGapMinutes,
    int? maxPerDay,
  }) async {
    final medicineId = await repo.saveMedicine(
      name: medicine,
      kind: MedicineKind.medicine,
      amount: Amount.one,
      unit: DoseUnit.tablet,
      onDemand: onDemand,
      times: onDemand ? const [] : [for (final h in hours) h * 60],
    );
    final id = await repo.savePlan(
      memberId: member.id,
      medicineId: medicineId,
      schedule: Schedule([
        Revision(
          from: today,
          unit: DoseUnit.tablet,
          onDemand: onDemand,
          minGapMinutes: minGapMinutes,
          maxPerDay: maxPerDay,
          slots: [
            for (final h in hours)
              DoseSlot(id: 'slot$h', minutes: h * 60, amount: Amount.one),
          ],
        ),
      ]),
    );
    return (db.select(db.plans)..where((p) => p.id.equals(id))).getSingle();
  }

  /// Counts what is left of a plan's medicine. Null stops following it.
  Future<void> count(
    Plan plan,
    double? amount, [
    DoseUnit unit = DoseUnit.tablet,
  ]) async {
    final id = plan.medicineId;
    final boxes = (await repo.boxes())[id] ?? const [];
    if (amount == null) {
      return repo.changePackages(id, remove: {for (final b in boxes) b.id});
    }
    return boxes.isEmpty
        ? addBox(plan, amount, unit: unit)
        : repo.changePackages(
            id,
            edit: {
              boxes.first.id: (
                amount: Value(amount),
                unit: unit,
                expires: boxes.first.expires,
              ),
            },
          );
  }

  Future<void> addBox(
    Plan plan,
    double? amount, {
    DoseUnit unit = DoseUnit.tablet,
    Day? expires,
  }) => repo.changePackages(
    plan.medicineId,
    add: [(amount: amount, unit: unit, expires: expires)],
  );

  Future<String> take(Plan plan, {String? slotId, DoseStatus? status}) =>
      repo.recordDose(
        plan: plan,
        slotId: slotId,
        day: today,
        status: status ?? DoseStatus.taken,
        amount: Amount.one,
        unit: DoseUnit.tablet,
        moment: now,
      );
}
