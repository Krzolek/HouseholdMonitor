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
  late final db = AppDatabase(NativeDatabase.memory());
  late final Repository repo;

  Day get today => Day.of(now);

  Future<Member> member(String name, {Day? birth, Sex? sex}) async {
    final id = await repo.saveMember(
      name: name,
      birthDate: birth,
      sex: sex,
      color: 0,
      tracked: MeasurementType.defaults,
    );
    return (await repo.watchMembers().first).firstWhere((m) => m.id == id);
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
    return (await repo.watchPlans().first).firstWhere((p) => p.id == id);
  }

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
