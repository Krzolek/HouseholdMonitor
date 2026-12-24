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

  group('over time', () {
    DateTime on(int day) => DateTime(2026, 1, day, 8);

    test('BMI uses the height known at each weight', () {
      final points = bmiHistory([
        Reading(MeasurementType.weight, 30, on(9)),
        Reading(MeasurementType.weight, 20, on(1)),
        Reading(MeasurementType.weight, 25, on(3)),
        Reading(MeasurementType.height, 100, on(2)),
        Reading(MeasurementType.height, 200, on(5)),
      ], birth: Day(2018, 1, 1));
      expect(points, [(at: on(3), value: 25), (at: on(9), value: 7.5)]);
    });

    test('the ratio keeps the last value of the other', () {
      final points = waistToHipHistory([
        Reading(MeasurementType.hip, 100, on(2)),
        Reading(MeasurementType.waist, 90, on(1)),
        Reading(MeasurementType.waist, 80, on(4)),
      ]);
      expect(points, [(at: on(2), value: 0.9), (at: on(4), value: 0.8)]);
    });

    test('axis steps are round and cover the values', () {
      expect(axisTicks(61.2, 68.9), [60, 62, 64, 66, 68, 70]);
      expect(axisTicks(120, 180), [120, 140, 160, 180]);
      for (final (low, high) in [(0.78, 0.81), (0.8, 0.8), (3.0, 499.0)]) {
        final ticks = axisTicks(low, high);
        expect(ticks.first, lessThanOrEqualTo(low));
        expect(ticks.last, greaterThanOrEqualTo(high));
        expect(ticks.length, inInclusiveRange(2, 8));
      }
    });
  });
}
