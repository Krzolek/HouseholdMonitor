import 'dart:convert';

import 'package:drift/drift.dart';

import 'database.dart';

const snapshotFormat = 'household-monitor';

class SnapshotException implements Exception {
  const SnapshotException(this.reason);

  final SnapshotProblem reason;

  @override
  String toString() => 'SnapshotException: ${reason.name}';
}

enum SnapshotProblem { notASnapshot, newerVersion }

/// Turns all rows into text and merges such text back in.
class SnapshotCodec {
  SnapshotCodec(this.db);

  final AppDatabase db;

  Future<String> export() => db.transaction(() async {
    final tables = <String, dynamic>{};
    for (final table in db.allTables) {
      final rows = await db
          .customSelect('SELECT * FROM ${table.actualTableName} ORDER BY id')
          .get();
      tables[table.actualTableName] = [for (final row in rows) row.data];
    }
    return jsonEncode({
      'format': snapshotFormat,
      'version': db.schemaVersion,
      'tables': tables,
    });
  });

  /// Throws when [text] cannot be used.
  void check(String text) => _parse(text);

  /// For each row, keeps the newest of the local and the incoming copy.
  Future<void> merge(String text) async {
    final tables = _parse(text);
    Future<int> changes() async {
      final query = db.customSelect('SELECT total_changes() AS n');
      return (await query.getSingle()).data['n'] as int;
    }

    final changed = await db.transaction(() async {
      final before = await changes();
      for (final table in db.allTables) {
        for (final row in tables[table.actualTableName]!) {
          await _write(table, row, onlyIfNewer: true);
        }
      }
      return await changes() != before;
    });
    // Announcing nothing new would make sync start again, forever.
    if (changed) db.markTablesUpdated(db.allTables);
  }

  /// Makes the data match [text] exactly. Rows are stamped as new, so other
  /// synced devices follow instead of bringing the old state back.
  Future<void> restore(
    String text, {
    required int now,
    required String device,
  }) async {
    final tables = _parse(text);
    await db.transaction(() async {
      for (final table in db.allTables) {
        final name = table.actualTableName;
        final newest = await db
            .customSelect('SELECT MAX(updated_at) AS m FROM $name')
            .getSingle();
        final last = newest.data['m'] as int? ?? 0;
        final stamp = now > last ? now : last + 1;
        await db.customStatement(
          'UPDATE $name SET deleted = 1, updated_at = ?, updated_by = ?',
          [stamp, device],
        );
        for (final row in tables[name]!) {
          await _write(table, {
            ...row,
            'updated_at': stamp,
            'updated_by': device,
          }, onlyIfNewer: false);
        }
      }
    });
    db.markTablesUpdated(db.allTables);
  }

  Map<String, List<Map<String, dynamic>>> _parse(String text) {
    try {
      final json = jsonDecode(text) as Map<String, dynamic>;
      if (json['format'] != snapshotFormat) {
        throw const SnapshotException(SnapshotProblem.notASnapshot);
      }
      if ((json['version'] as int) > db.schemaVersion) {
        throw const SnapshotException(SnapshotProblem.newerVersion);
      }
      final tables = json['tables'] as Map<String, dynamic>;
      if (json['version'] == 2) {
        tables['packages'] = [
          for (final m in tables['medicines'] as List? ?? const [])
            if (m['stock'] != null || m['expires'] != null) _firstPackage(m),
        ];
      }
      final result = <String, List<Map<String, dynamic>>>{};
      for (final table in db.allTables) {
        final rows = [
          for (final row in tables[table.actualTableName] as List? ?? const [])
            Map<String, dynamic>.from(row as Map),
        ];
        // Reading every row now means a damaged file changes nothing.
        for (final row in rows) {
          table.map(row);
        }
        result[table.actualTableName] = rows;
      }
      return result;
    } on SnapshotException {
      rethrow;
    } catch (_) {
      throw const SnapshotException(SnapshotProblem.notASnapshot);
    }
  }

  /// Version 2 kept one count and date in the medicine itself. Gives the same
  /// row as the database upgrade does.
  Map<String, dynamic> _firstPackage(Map m) => {
    for (final same in ['id', 'updated_at', 'updated_by', 'deleted', 'expires'])
      same: m[same],
    'medicine_id': m['id'],
    'amount': m['stock'],
    'unit': m['stock_unit'] ?? m['default_unit'],
    'counted_at': m['stock_at'] ?? m['updated_at'],
  };

  Future<void> _write(
    TableInfo<Table, dynamic> table,
    Map<String, dynamic> row, {
    required bool onlyIfNewer,
  }) {
    final columns = [
      for (final c in table.$columns)
        if (row.containsKey(c.name)) c.name,
    ];
    final name = table.actualTableName;
    final updates = columns
        .where((c) => c != 'id')
        .map((c) => '"$c" = excluded."$c"')
        .join(', ');
    return db.customStatement(
      'INSERT INTO $name (${columns.map((c) => '"$c"').join(', ')}) '
      'VALUES (${List.filled(columns.length, '?').join(', ')}) '
      'ON CONFLICT(id) DO UPDATE SET $updates'
      '${onlyIfNewer ? ' WHERE (excluded.updated_at, excluded.updated_by) > ($name.updated_at, $name.updated_by)' : ''}',
      [for (final c in columns) row[c]],
    );
  }
}
