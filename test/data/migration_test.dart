import 'package:drift_dev/api/migrations_native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:household_monitor/data/database.dart';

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
    await verifier.migrateAndValidate(db, 2);
    final row = await db.select(db.medicines).getSingle();
    expect(row.name, 'Iron');
    expect(row.updatedAt, 5);
    expect(row.defaultTimes, [480]);
    expect(row.stock, isNull);
    expect(row.expires, isNull);
  });
}
