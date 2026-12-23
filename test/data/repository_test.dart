import 'package:flutter_test/flutter_test.dart';
import 'package:household_monitor/domain/amount.dart';
import 'package:household_monitor/domain/body.dart';
import 'package:household_monitor/domain/schedule.dart';

import 'fixtures.dart';

void main() {
  late TestDevice device;
  setUp(() => device = TestDevice('phone'));
  tearDown(() => device.db.close());

  test('one medicine can have a different plan for each person', () async {
    final repo = device.repo;
    final ann = await device.member('Ann');
    final bob = await device.member('Bob');
    final first = await device.plan(ann, 'Vitamin D');
    await repo.savePlan(
      memberId: bob.id,
      medicineId: first.medicineId,
      schedule: Schedule([
        Revision(
          from: device.today,
          unit: DoseUnit.tablet,
          slots: [
            for (final h in [8, 14, 20])
              DoseSlot(id: '$h', minutes: h * 60, amount: Amount(1, 2)),
          ],
        ),
      ]),
    );
    final plans = await repo.watchPlans().first;
    final counts = {
      for (final p in plans)
        p.memberId: p.schedule.slotsOn(device.today).length,
    };
    expect(counts, {ann.id: 1, bob.id: 3});
  });

  test('ticking the same slot again replaces the record', () async {
    final plan = await device.plan(await device.member('Ann'), 'Iron');
    await device.take(plan, slotId: 'slot8');
    await device.take(plan, slotId: 'slot8', status: DoseStatus.skipped);
    final logs = await device.repo.watchLogsOn(device.today).first;
    expect(logs.single.status, DoseStatus.skipped);
  });

  test('on-demand doses add up, and one can be undone', () async {
    final plan = await device.plan(
      await device.member('Ann'),
      'Fever syrup',
      onDemand: true,
    );
    final first = await device.take(plan);
    device.now = device.now.add(const Duration(hours: 6));
    await device.take(plan);
    final since = device.now.subtract(const Duration(days: 1));
    expect(await device.repo.watchTakenSince(since).first, hasLength(2));
    await device.repo.deleteDose(first);
    expect(await device.repo.watchTakenSince(since).first, hasLength(1));
  });

  test('removing a medicine keeps its history and name', () async {
    final plan = await device.plan(await device.member('Ann'), 'Iron');
    await device.take(plan, slotId: 'slot8');
    await device.repo.deleteMedicine(plan.medicineId);
    expect(await device.repo.watchMedicines().first, isEmpty);
    expect(await device.repo.watchPlans().first, isEmpty);
    expect(await device.repo.watchLogsOn(device.today).first, hasLength(1));
    final names = await device.repo.watchMedicineNames().first;
    expect(names[plan.medicineId]!.name, 'Iron');
  });

  test('removing a member removes only their records', () async {
    final ann = await device.member('Ann');
    final bob = await device.member('Bob');
    for (final m in [ann, bob]) {
      await device.take(await device.plan(m, 'Iron'), slotId: 'slot8');
      await device.repo.saveMeasurements(m.id, {
        MeasurementType.weight: 70,
      }, device.now);
    }
    await device.repo.deleteMember(ann.id);
    expect((await device.repo.watchMembers().first).single.id, bob.id);
    expect((await device.repo.watchPlans().first).single.memberId, bob.id);
    final logs = await device.repo.watchLogsOn(device.today).first;
    expect(logs.single.memberId, bob.id);
    expect(await device.repo.watchMeasurements(ann.id).first, isEmpty);
    expect(await device.repo.watchMeasurements(bob.id).first, hasLength(1));
  });
}
