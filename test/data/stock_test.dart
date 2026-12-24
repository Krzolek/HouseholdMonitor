import 'dart:convert';

import 'package:drift/drift.dart' show Value;
import 'package:flutter_test/flutter_test.dart';
import 'package:household_monitor/data/database.dart';
import 'package:household_monitor/data/snapshot.dart';
import 'package:household_monitor/domain/amount.dart';
import 'package:household_monitor/domain/day.dart';
import 'package:household_monitor/domain/schedule.dart';
import 'package:household_monitor/domain/stock.dart';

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
      totalOf((await d.repo.boxes())[plan.medicineId] ?? const [])?.amount;

  Future<List<double?>> each(TestDevice d, Plan plan) async => [
    for (final b in (await d.repo.boxes())[plan.medicineId]!) b.amount,
  ];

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
    );
    expect(await left(phone, plan), 4);
    final box = (await phone.repo.boxes())[plan.medicineId]!.single;
    await phone.repo.changePackages(
      plan.medicineId,
      edit: {
        box.id: (
          amount: const Value.absent(),
          unit: box.unit,
          expires: Day(2026, 5, 31),
        ),
      },
    );
    final after = (await phone.repo.boxes())[plan.medicineId]!.single;
    expect((after.amount, after.expires), (4, Day(2026, 5, 31)));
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

  test('the box that expires first is used first, then the next', () async {
    final plan = await phone.plan(await phone.member('Ann'), 'Iron');
    await phone.addBox(plan, 10, expires: Day(2027, 1, 31));
    await phone.addBox(plan, 1, expires: Day(2026, 3, 31));
    later();
    await phone.take(plan);
    final undone = await phone.take(plan);
    expect(await each(phone, plan), [0, 9]);
    await sync();
    expect(await each(pc, plan), [0, 9]);
    await phone.repo.deleteDose(undone);
    expect(await each(phone, plan), [0, 10]);
  });

  test('throwing one box away does not change the others', () async {
    final plan = await phone.plan(await phone.member('Ann'), 'Iron');
    await phone.addBox(plan, 10, expires: Day(2027, 1, 31));
    await phone.addBox(plan, 5, expires: Day(2026, 3, 31));
    later();
    await phone.take(plan);
    later();
    final first = (await phone.repo.boxes())[plan.medicineId]!.first;
    expect(first.amount, 4);
    await phone.repo.changePackages(plan.medicineId, remove: {first.id});
    expect(await each(phone, plan), [10]);
  });

  test('a new box replaces an empty one, and boxes add up', () async {
    final plan = await phone.plan(await phone.member('Ann'), 'Iron');
    await phone.addBox(plan, 1);
    later();
    await phone.take(plan);
    await phone.take(plan);
    expect(await each(phone, plan), [0]);
    later();
    await phone.addBox(plan, 30);
    expect(await each(phone, plan), [30]);
    await phone.addBox(plan, 20);
    expect(await left(phone, plan), 50);
  });

  test('two devices each adding a box keep both', () async {
    final plan = await phone.plan(await phone.member('Ann'), 'Iron');
    await sync();
    await phone.addBox(plan, 10);
    await pc.addBox(plan, 20);
    await sync();
    expect(await left(phone, plan), 30);
    expect(await left(pc, plan), 30);
  });

  test('stock from a version 2 file becomes a package, only once', () async {
    final plan = await phone.plan(await phone.member('Ann'), 'Iron');
    final json = jsonDecode(
      await SnapshotCodec(phone.db).export(),
    ) as Map<String, dynamic>;
    json['version'] = 2;
    final tables = json['tables'] as Map..remove('packages');
    ((tables['medicines'] as List).single as Map<String, dynamic>).addAll({
      'stock': 7.0,
      'stock_unit': 'tablet',
      'stock_at': phone.now.millisecondsSinceEpoch,
      'expires': '2026-05-31',
    });
    final text = jsonEncode(json);
    for (var i = 0; i < 2; i++) {
      await SnapshotCodec(pc.db).merge(text);
    }
    final box = (await pc.repo.boxes())[plan.medicineId]!.single;
    expect((box.amount, box.expires), (7, Day(2026, 5, 31)));
  });

  test('a backup from version 1 still loads', () async {
    final plan = await phone.plan(await phone.member('Ann'), 'Iron');
    final json = jsonDecode(
      await SnapshotCodec(phone.db).export(),
    ) as Map<String, dynamic>;
    json['version'] = 1;
    (json['tables'] as Map).remove('packages');
    await SnapshotCodec(pc.db).merge(jsonEncode(json));
    expect((await pc.repo.medicine(plan.medicineId)).name, 'Iron');
  });
}
