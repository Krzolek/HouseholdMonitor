import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:household_monitor/data/snapshot.dart';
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

  Future<String> export(TestDevice d) => SnapshotCodec(d.db).export();
  Future<void> send(TestDevice from, TestDevice to) async =>
      SnapshotCodec(to.db).merge(await export(from));
  Future<void> expectSame() async =>
      expect(jsonDecode(await export(phone)), jsonDecode(await export(pc)));

  test('devices end up the same, whoever syncs first', () async {
    await phone.member('Ann');
    await pc.member('Bob');
    await send(phone, pc);
    await send(pc, phone);
    await expectSame();
    expect(await phone.repo.watchMembers().first, hasLength(2));
    final before = await export(phone);
    await send(pc, phone);
    expect(await export(phone), before);
  });

  test('the newest change wins in either direction', () async {
    final plan = await phone.plan(await phone.member('Ann'), 'Iron');
    await phone.take(plan, slotId: 'slot8');
    await send(phone, pc);
    phone.now = phone.now.add(const Duration(minutes: 1));
    await phone.take(plan, slotId: 'slot8');
    pc.now = pc.now.add(const Duration(minutes: 2));
    await pc.take(plan, slotId: 'slot8', status: DoseStatus.skipped);
    await send(phone, pc);
    await send(pc, phone);
    await expectSame();
    final log = (await phone.repo.watchLogsOn(phone.today).first).single;
    expect(log.status, DoseStatus.skipped);
  });

  test('a deletion is not undone by an older copy', () async {
    final ann = await phone.member('Ann');
    await send(phone, pc);
    await phone.repo.deleteMember(ann.id);
    await send(pc, phone);
    expect(await phone.repo.watchMembers().first, isEmpty);
    await send(phone, pc);
    expect(await pc.repo.watchMembers().first, isEmpty);
  });

  test('a device whose clock is behind can still edit', () async {
    final ann = await phone.member('Ann');
    await send(phone, pc);
    pc.now = pc.now.subtract(const Duration(days: 1));
    await pc.repo.saveMember(
      id: ann.id,
      name: 'Anna',
      color: 0,
      tracked: const {},
    );
    await send(pc, phone);
    expect((await phone.repo.watchMembers().first).single.name, 'Anna');
  });

  test('both devices ticking one dose offline leaves two records', () async {
    final plan = await phone.plan(await phone.member('Ann'), 'Iron');
    await send(phone, pc);
    await phone.take(plan, slotId: 'slot8');
    await pc.take(plan, slotId: 'slot8');
    await send(pc, phone);
    expect(await phone.repo.watchLogsOn(phone.today).first, hasLength(2));
  });

  test('restoring a backup brings back the old state everywhere', () async {
    final ann = await phone.member('Ann');
    final backup = await export(phone);
    await phone.repo.deleteMember(ann.id);
    await phone.member('Bob');
    await send(phone, pc);
    await SnapshotCodec(phone.db).restore(backup, now: 0, device: 'phone');
    expect((await phone.repo.watchMembers().first).single.name, 'Ann');
    await send(pc, phone);
    await send(phone, pc);
    expect((await pc.repo.watchMembers().first).single.name, 'Ann');
  });

  test('a bad file is refused and changes nothing', () async {
    await phone.member('Ann');
    final before = await export(phone);
    final good = jsonDecode(before) as Map<String, dynamic>;
    final newer = jsonEncode({...good, 'version': 99});
    final damaged = before.replaceFirst('"name":"Ann"', '"name":null');
    expect(damaged, isNot(before));
    final codec = SnapshotCodec(phone.db);
    for (final text in ['', '{}', '[]', 'x', newer, damaged]) {
      await expectLater(
        codec.restore(text, now: 1, device: 'phone'),
        throwsA(isA<SnapshotException>()),
        reason: text,
      );
    }
    expect(await export(phone), before);
  });
}
