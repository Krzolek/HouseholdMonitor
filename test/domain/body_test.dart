import 'package:flutter_test/flutter_test.dart';
import 'package:household_monitor/domain/body.dart';
import 'package:household_monitor/domain/day.dart';

void main() {
  Reading read(MeasurementType t, double v, int year, [int hour = 8]) =>
      Reading(t, v, DateTime(year, 6, 1, hour));
  const weight = MeasurementType.weight;
  const height = MeasurementType.height;
  final adult = Day(1980, 1, 1);

  test('age counts birthdays', () {
    expect(ageOn(Day(2026, 5, 31), Day(2008, 6, 1)), 17);
    expect(ageOn(Day(2026, 6, 1), Day(2008, 6, 1)), 18);
  });

  test('BMI and its adult categories', () {
    BmiCategory? category(double kg) => bodyMassIndex([
      read(height, 200, 2026),
      read(weight, kg, 2026),
    ], birth: adult)!.category;
    expect(category(73.9), BmiCategory.underweight);
    expect(category(74), BmiCategory.normal);
    expect(category(100), BmiCategory.overweight);
    expect(category(120), BmiCategory.obese);
  });

  test('children and people of unknown age get no category', () {
    final readings = [read(height, 100, 2026), read(weight, 16, 2026)];
    for (final birth in [null, Day(2022, 1, 1)]) {
      final bmi = bodyMassIndex(readings, birth: birth)!;
      expect(bmi.value, closeTo(16, 0.001));
      expect(bmi.category, isNull);
    }
  });

  test('a child is not measured against a later height', () {
    final readings = [read(height, 120, 2026), read(weight, 16, 2025)];
    expect(bodyMassIndex(readings, birth: Day(2020, 1, 1)), isNull);
    expect(bodyMassIndex(readings, birth: adult), isNotNull);
  });

  test('a height entered later the same day counts', () {
    final readings = [read(height, 100, 2026, 9), read(weight, 16, 2026)];
    expect(bodyMassIndex(readings), isNotNull);
  });

  test('waist-to-hip uses the thresholds for each sex', () {
    final readings = [
      read(MeasurementType.waist, 87, 2026),
      read(MeasurementType.hip, 100, 2026),
    ];
    bool? risk(Sex? sex, Day? birth) =>
        waistToHip(readings, sex: sex, birth: birth)!.increasedRisk;
    expect(risk(Sex.female, adult), isTrue);
    expect(risk(Sex.male, adult), isFalse);
    expect(risk(null, adult), isNull);
    expect(risk(Sex.female, Day(2015, 1, 1)), isNull);
  });
}
