import 'dart:convert';

import 'package:drift/drift.dart' show Value;
import 'package:flutter_test/flutter_test.dart';
import 'package:household_monitor/data/database.dart';
import 'package:household_monitor/data/snapshot.dart';
import 'package:household_monitor/domain/amount.dart';
import 'package:household_monitor/domain/day.dart';
import 'package:household_monitor/domain/schedule.dart';

import 'fixtures.dart';

void main() {
  late TestDevice phone;
  late TestDevice pc;
  setUp(() {
    phone = TestDevice('phone');
    pc = TestDevice('pc');
  });
  tearDown(() async {
    await phone.db.close();
    await pc.db.close();
  });

  Future<void> sync() async {
    for (final (from, to) in [(phone, pc), (pc, phone)]) {
      await SnapshotCodec(to.db).merge(await SnapshotCodec(from.db).export());
    }
  }

  Future<double?> left(TestDevice d, Plan plan) async =>
      (await d.repo.left())[plan.medicineId]?.amount;

  void later() {
    phone.now = phone.now.add(const Duration(minutes: 1));
    pc.now = phone.now;
  }

  test('doses recorded apart on two devices are both subtracted', () async {
    final plan = await phone.plan(
      await phone.member('Ann'),
      'Iron',
      hours: [8, 20],
    );
    await phone.take(plan, slotId: 'slot8');
    later();
    await phone.count(plan, 10);
    await sync();
    expect(await left(pc, plan), 10);
    later();
    await phone.take(plan);
    await pc.take(plan);
    await pc.take(plan, slotId: 'slot20', status: DoseStatus.skipped);
    await sync();
    expect(await left(phone, plan), 8);
    expect(await left(pc, plan), 8);
  });

  test('undo gives the dose back, and a new count starts again', () async {
    final plan = await phone.plan(await phone.member('Ann'), 'Iron');
    await phone.count(plan, 1);
    later();
    final id = await phone.take(plan);
    await phone.take(plan);
    expect(await left(phone, plan), 0);
    await phone.repo.deleteDose(id);
    expect(await left(phone, plan), 0);
    later();
    await phone.count(plan, 30);
    expect(await left(phone, plan), 30);
    await phone.count(plan, null);
    expect(await left(phone, plan), isNull);
  });

  test('other edits keep the count', () async {
    final plan = await phone.plan(await phone.member('Ann'), 'Iron');
    await phone.count(plan, 5);
    later();
    await phone.take(plan);
    later();
    await phone.repo.saveMedicine(
      id: plan.medicineId,
      name: 'Iron plus',
      kind: MedicineKind.supplement,
      amount: Amount.one,
      unit: DoseUnit.tablet,
      expires: Value(Day(2026, 5, 31)),
    );
    expect(await left(phone, plan), 4);
    final medicine = await phone.repo.medicine(plan.medicineId);
    expect(medicine.expires, Day(2026, 5, 31));
  });

  test('removing a person does not bring back what they took', () async {
    final ann = await phone.member('Ann');
    final plan = await phone.plan(ann, 'Iron');
    await phone.count(plan, 5);
    later();
    await phone.take(plan);
    later();
    await phone.repo.deleteMember(ann.id);
    expect(await left(phone, plan), 4);
  });

  test('spoons are taken from a bottle in ml', () async {
    final plan = await phone.plan(await phone.member('Ann'), 'Syrup');
    await phone.count(plan, 100, DoseUnit.ml);
    later();
    await phone.repo.recordDose(
      plan: plan,
      day: phone.today,
      status: DoseStatus.taken,
      amount: Amount(1, 2),
      unit: DoseUnit.teaspoon,
      moment: phone.now,
    );
    expect(await left(phone, plan), 97.5);
  });

  test('a backup from version 1 still loads', () async {
    final plan = await phone.plan(await phone.member('Ann'), 'Iron');
    final json = jsonDecode(
      await SnapshotCodec(phone.db).export(),
    ) as Map<String, dynamic>;
    json['version'] = 1;
    for (final row in (json['tables'] as Map)['medicines'] as List) {
      for (final added in ['stock', 'stock_unit', 'stock_at', 'expires']) {
        expect((row as Map).containsKey(added), isTrue);
        row.remove(added);
      }
    }
    await SnapshotCodec(pc.db).merge(jsonEncode(json));
    expect((await pc.repo.medicine(plan.medicineId)).name, 'Iron');
  });
}
