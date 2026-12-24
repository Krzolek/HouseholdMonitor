import 'package:drift_dev/api/migrations_native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:household_monitor/data/database.dart';
import 'package:household_monitor/domain/day.dart';
import 'package:household_monitor/domain/schedule.dart';

import 'schema/schema.dart';

void main() {
  test('version 1 data survives the upgrade', () async {
    final verifier = SchemaVerifier(GeneratedHelper());
    final old = await verifier.schemaAt(1);
    old.rawDatabase.execute(
      'INSERT INTO medicines (id, updated_at, updated_by, name, kind, '
      'default_amount, default_unit, default_on_demand, default_times) '
      "VALUES ('m', 5, 'phone', 'Iron', 'medicine', '1/2', 'tablet', 0, "
      "'[480]')",
    );
    final db = AppDatabase(old.newConnection());
    addTearDown(db.close);
    await verifier.migrateAndValidate(db, 3);
    final row = await db.select(db.medicines).getSingle();
    expect(row.name, 'Iron');
    expect(row.updatedAt, 5);
    expect(row.defaultTimes, [480]);
    expect(await db.select(db.packages).get(), isEmpty);
  });

  test('version 2 stock and expiry become the first package', () async {
    final verifier = SchemaVerifier(GeneratedHelper());
    final old = await verifier.schemaAt(2);
    for (final (id, more) in [
      ('counted', "12.5, 'ml', 100, '2026-05-31'"),
      ('dated', "NULL, NULL, NULL, '2026-06-30'"),
      ('plain', 'NULL, NULL, NULL, NULL'),
    ]) {
      old.rawDatabase.execute(
        'INSERT INTO medicines (id, updated_at, updated_by, name, kind, '
        'default_amount, default_unit, default_on_demand, default_times, '
        'stock, stock_unit, stock_at, expires) '
        "VALUES ('$id', 5, 'phone', '$id', 'medicine', '1', 'tablet', 0, "
        "'[]', $more)",
      );
    }
    final db = AppDatabase(old.newConnection());
    addTearDown(db.close);
    await verifier.migrateAndValidate(db, 3);
    expect(await db.select(db.medicines).get(), hasLength(3));
    final found = {for (final p in await db.select(db.packages).get()) p.id: p};
    expect(found.keys, {'counted', 'dated'});
    final counted = found['counted']!;
    expect(counted.medicineId, 'counted');
    expect(counted.amount, 12.5);
    expect(counted.unit, DoseUnit.ml);
    expect(counted.expires, Day(2026, 5, 31));
    expect(counted.countedAt.millisecondsSinceEpoch, 100);
    expect(counted.updatedAt, 5);
    expect(found['dated']!.amount, isNull);
    expect(found['dated']!.unit, DoseUnit.tablet);
  });
}
