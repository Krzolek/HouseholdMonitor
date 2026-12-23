import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:household_monitor/data/snapshot.dart';
import 'package:household_monitor/data/sync.dart';

import 'fixtures.dart';

void main() {
  late Directory folder;
  late TestDevice laptop;
  late TestDevice desktop;
  late Synchronizer laptopSync;
  late Synchronizer desktopSync;

  Synchronizer sync(TestDevice d) =>
      Synchronizer(SnapshotCodec(d.db), FolderStore(folder.path), d.name);

  setUp(() {
    folder = Directory.systemTemp.createTempSync('household_test');
    laptop = TestDevice('laptop');
    desktop = TestDevice('desktop');
    laptopSync = sync(laptop);
    desktopSync = sync(desktop);
  });
  tearDown(() async {
    await laptop.db.close();
    await desktop.db.close();
    folder.deleteSync(recursive: true);
  });

  File file(String name) => File('${folder.path}/$name');
  Future<List<String>> names(TestDevice d) async => [
    for (final m in await d.repo.watchMembers().first) m.name,
  ];

  test('two devices share a folder without touching each other', () async {
    await laptop.member('Ann');
    await desktop.member('Bob');
    await laptopSync.run();
    final laptopFile = file('household-laptop.json').readAsStringSync();
    await desktopSync.run();
    expect(file('household-laptop.json').readAsStringSync(), laptopFile);
    await laptopSync.run();
    expect(await names(laptop), ['Ann', 'Bob']);
    expect(await names(desktop), ['Ann', 'Bob']);
    expect(folder.listSync(), hasLength(2));
  });

  test('other and damaged files are left alone, then retried', () async {
    file('holiday.json').writeAsStringSync('mine');
    file('household-desktop.json').writeAsStringSync('{"format":"house');
    await laptop.member('Ann');
    expect(await laptopSync.run(), ['household-desktop.json']);
    expect(file('holiday.json').readAsStringSync(), 'mine');
    await desktop.member('Bob');
    await desktopSync.run();
    expect(await laptopSync.run(), isEmpty);
    expect(await names(laptop), ['Ann', 'Bob']);
  });

  test('nothing is written or announced when nothing changed', () async {
    await desktop.member('Bob');
    await desktopSync.run();
    await laptopSync.run();
    var announced = 0;
    final updates = laptop.db.tableUpdates().listen((_) => announced++);
    final own = file('household-laptop.json');
    final old = DateTime(2020);
    own.setLastModifiedSync(old);
    await sync(laptop).codec
        .merge(file('household-desktop.json').readAsStringSync());
    await laptopSync.run();
    await pumpEventQueue();
    expect(announced, 0);
    expect(own.lastModifiedSync(), old);
    await updates.cancel();
  });

  test('a missing folder is an error, not an empty household', () async {
    await laptop.member('Ann');
    final gone = Synchronizer(
      SnapshotCodec(laptop.db),
      FolderStore('${folder.path}/gone'),
      'laptop',
    );
    await expectLater(gone.run(), throwsA(isA<FileSystemException>()));
    expect(await names(laptop), ['Ann']);
  });
}
