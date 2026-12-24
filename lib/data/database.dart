import 'dart:convert';

import 'package:drift/drift.dart';
import 'package:drift_flutter/drift_flutter.dart';
import 'package:path_provider/path_provider.dart';

import '../domain/amount.dart';
import '../domain/body.dart';
import '../domain/day.dart';
import '../domain/schedule.dart';

part 'database.g.dart';

class DayConverter extends TypeConverter<Day, String> {
  const DayConverter();
  @override
  Day fromSql(String fromDb) => Day.parse(fromDb);
  @override
  String toSql(Day value) => '$value';
}

class AmountConverter extends TypeConverter<Amount, String> {
  const AmountConverter();
  @override
  Amount fromSql(String fromDb) => Amount.parse(fromDb);
  @override
  String toSql(Amount value) => '$value';
}

class MomentConverter extends TypeConverter<DateTime, int> {
  const MomentConverter();
  @override
  DateTime fromSql(int fromDb) => DateTime.fromMillisecondsSinceEpoch(fromDb);
  @override
  int toSql(DateTime value) => value.millisecondsSinceEpoch;
}

class ScheduleConverter extends TypeConverter<Schedule, String> {
  const ScheduleConverter();
  @override
  Schedule fromSql(String fromDb) =>
      Schedule.fromJson(jsonDecode(fromDb) as List);
  @override
  String toSql(Schedule value) => jsonEncode(value.toJson());
}

class MinutesConverter extends TypeConverter<List<int>, String> {
  const MinutesConverter();
  @override
  List<int> fromSql(String fromDb) => (jsonDecode(fromDb) as List).cast<int>();
  @override
  String toSql(List<int> value) => jsonEncode(value);
}

class MeasurementTypesConverter
    extends TypeConverter<Set<MeasurementType>, String> {
  const MeasurementTypesConverter();
  @override
  Set<MeasurementType> fromSql(String fromDb) => {
    for (final name in jsonDecode(fromDb) as List)
      ?MeasurementType.values.asNameMap()[name],
  };
  @override
  String toSql(Set<MeasurementType> value) =>
      jsonEncode([for (final t in value) t.name]);
}

/// Columns that let any two copies of the data be merged.
mixin Synced on Table {
  TextColumn get id => text()();
  IntColumn get updatedAt => integer()();
  TextColumn get updatedBy => text()();
  BoolColumn get deleted => boolean().withDefault(const Constant(false))();

  @override
  Set<Column> get primaryKey => {id};
}

class Members extends Table with Synced {
  TextColumn get name => text()();
  TextColumn get birthDate => text().map(const DayConverter()).nullable()();
  TextColumn get sex => textEnum<Sex>().nullable()();
  IntColumn get color => integer()();
  TextColumn get tracked => text().map(const MeasurementTypesConverter())();
}

/// The bank of medicines and supplements shared by the household.
class Medicines extends Table with Synced {
  TextColumn get name => text()();
  TextColumn get kind => textEnum<MedicineKind>()();
  TextColumn get note => text().withDefault(const Constant(''))();
  TextColumn get defaultAmount => text().map(const AmountConverter())();
  TextColumn get defaultUnit => textEnum<DoseUnit>()();
  BoolColumn get defaultOnDemand => boolean()();
  TextColumn get defaultTimes => text().map(const MinutesConverter())();
}

/// One box or bottle of a medicine.
@TableIndex(name: 'packages_medicine', columns: {#medicineId})
class Packages extends Table with Synced {
  TextColumn get medicineId => text()();

  /// How much there was at [countedAt], or null when only the expiry date is
  /// followed. Doses taken later are subtracted when reading, so that devices
  /// which recorded doses separately still agree after a sync.
  RealColumn get amount => real().nullable()();
  TextColumn get unit => textEnum<DoseUnit>()();
  TextColumn get expires => text().map(const DayConverter()).nullable()();
  IntColumn get countedAt => integer().map(const MomentConverter())();
}

class Plans extends Table with Synced {
  TextColumn get memberId => text()();
  TextColumn get medicineId => text()();
  TextColumn get schedule => text().map(const ScheduleConverter())();
  TextColumn get endDate => text().map(const DayConverter()).nullable()();
}

@TableIndex(name: 'dose_logs_day', columns: {#day})
@TableIndex(name: 'dose_logs_moment', columns: {#moment})
class DoseLogs extends Table with Synced {
  TextColumn get planId => text()();
  TextColumn get memberId => text()();
  TextColumn get medicineId => text()();

  /// The slot this dose belongs to, or null when it was on demand.
  TextColumn get slotId => text().nullable()();
  TextColumn get day => text().map(const DayConverter())();
  TextColumn get status => textEnum<DoseStatus>()();
  TextColumn get amount => text().map(const AmountConverter())();
  TextColumn get unit => textEnum<DoseUnit>()();

  /// When it was taken or skipped.
  IntColumn get moment => integer().map(const MomentConverter())();
  TextColumn get givenBy => text().withDefault(const Constant(''))();
  TextColumn get note => text().withDefault(const Constant(''))();
}

@TableIndex(name: 'measurements_member', columns: {#memberId})
class Measurements extends Table with Synced {
  TextColumn get memberId => text()();
  TextColumn get type => textEnum<MeasurementType>()();
  RealColumn get value => real()();
  IntColumn get moment => integer().map(const MomentConverter())();
}

@DriftDatabase(
  tables: [Members, Medicines, Packages, Plans, DoseLogs, Measurements],
)
class AppDatabase extends _$AppDatabase {
  AppDatabase([QueryExecutor? executor])
    : super(
        executor ??
            driftDatabase(
              name: 'household',
              // Not the default documents folder: on Windows that is often
              // uploaded by OneDrive.
              native: const DriftNativeOptions(
                databaseDirectory: getApplicationSupportDirectory,
              ),
            ),
      );

  @override
  int get schemaVersion => 3;

  @override
  MigrationStrategy get migration => MigrationStrategy(
    onUpgrade: (m, from, to) async {
      if (from < 3) {
        await m.createTable(packages);
        await m.create(packagesMedicine);
      }
      if (from == 2) {
        // The one stock count and expiry date become the first package. Its
        // id is the same everywhere, so synced devices do not double it.
        // `SnapshotCodec` does the same to older backups.
        await customStatement(
          'INSERT INTO packages (id, updated_at, updated_by, deleted, '
          'medicine_id, amount, unit, expires, counted_at) '
          'SELECT id, updated_at, updated_by, deleted, id, stock, '
          'COALESCE(stock_unit, default_unit), expires, '
          'COALESCE(stock_at, updated_at) FROM medicines '
          'WHERE stock IS NOT NULL OR expires IS NOT NULL',
        );
        for (final old in ['stock', 'stock_unit', 'stock_at', 'expires']) {
          await m.dropColumn(medicines, old);
        }
      }
    },
  );
}
