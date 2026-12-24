import 'day.dart';

enum MeasurementType {
  weight('kg', 0.2, 500, 1),
  height('cm', 20, 260, 1),
  waist('cm', 10, 300, 1),
  hip('cm', 10, 300, 1),
  chest('cm', 10, 300, 1),
  neck('cm', 5, 100, 1),
  arm('cm', 3, 100, 1),
  thigh('cm', 5, 150, 1),
  calf('cm', 3, 100, 1),
  head('cm', 15, 80, 1),
  bodyFat('%', 1, 75, 1),
  temperature('°C', 30, 45, 1),
  systolic('mmHg', 40, 300, 0),
  diastolic('mmHg', 20, 200, 0),
  pulse('bpm', 20, 300, 0);

  const MeasurementType(this.unit, this.min, this.max, this.decimals);

  final String unit;

  /// Values outside this range are treated as typing mistakes.
  final double min;
  final double max;
  final int decimals;

  static const defaults = {weight, height};
}

enum Sex { female, male }

enum BmiCategory { underweight, normal, overweight, obese }

class Reading {
  const Reading(this.type, this.value, this.at);

  final MeasurementType type;
  final double value;
  final DateTime at;
}

class Bmi {
  const Bmi(this.value, this.category);

  final double value;

  /// Null unless the person is known to be an adult.
  final BmiCategory? category;
}

class WaistHip {
  const WaistHip(this.ratio, this.increasedRisk);

  final double ratio;

  /// Null unless the person is known to be an adult of known sex.
  final bool? increasedRisk;
}

int ageOn(Day day, Day birth) {
  final hadBirthday =
      day.month > birth.month ||
      (day.month == birth.month && day.day >= birth.day);
  return day.year - birth.year - (hadBirthday ? 0 : 1);
}

Reading? latestReading(
  Iterable<Reading> readings,
  MeasurementType type, {
  DateTime? until,
}) {
  Reading? latest;
  for (final r in readings) {
    if (r.type != type || (until != null && r.at.isAfter(until))) continue;
    if (latest == null || r.at.isAfter(latest.at)) latest = r;
  }
  return latest;
}

/// BMI for one weight, using the height known at that time.
Bmi? _bmiAt(Reading weight, Iterable<Reading> readings, Day? birth) {
  final adult = birth != null && ageOn(Day.of(weight.at), birth) >= 18;
  // The end of the day, so a height entered just after the weight counts.
  final height =
      latestReading(
        readings,
        MeasurementType.height,
        until: Day.of(weight.at).addDays(1).at(0),
      ) ??
      (adult ? latestReading(readings, MeasurementType.height) : null);
  if (height == null) return null;
  final metres = height.value / 100;
  final value = weight.value / (metres * metres);
  return Bmi(
    value,
    !adult
        ? null
        : value < 18.5
        ? BmiCategory.underweight
        : value < 25
        ? BmiCategory.normal
        : value < 30
        ? BmiCategory.overweight
        : BmiCategory.obese,
  );
}

/// BMI for the newest weight.
Bmi? bodyMassIndex(Iterable<Reading> readings, {Day? birth}) {
  final weight = latestReading(readings, MeasurementType.weight);
  return weight == null ? null : _bmiAt(weight, readings, birth);
}

/// A value at a moment, for charts.
typedef Point = ({DateTime at, double value});

/// Readings of one type, oldest first.
List<Point> history(Iterable<Reading> readings, MeasurementType type) => [
  for (final r in readings)
    if (r.type == type) (at: r.at, value: r.value),
]..sort((a, b) => a.at.compareTo(b.at));

List<Point> bmiHistory(Iterable<Reading> readings, {Day? birth}) {
  final heights = [
    for (final r in readings)
      if (r.type == MeasurementType.height) r,
  ];
  return [
    for (final w in history(readings, MeasurementType.weight))
      if (_bmiAt(Reading(MeasurementType.weight, w.value, w.at), heights, birth)
          case final bmi?)
        (at: w.at, value: bmi.value),
  ];
}

/// The ratio each time waist or hip was measured, with the other as last known.
List<Point> waistToHipHistory(Iterable<Reading> readings) {
  final relevant = [
    for (final r in readings)
      if (r.type == MeasurementType.waist || r.type == MeasurementType.hip) r,
  ]..sort((a, b) => a.at.compareTo(b.at));
  final found = <DateTime, double>{};
  double? waist;
  double? hip;
  for (final r in relevant) {
    r.type == MeasurementType.waist ? waist = r.value : hip = r.value;
    if (waist != null && hip != null) found[r.at] = waist / hip;
  }
  return [
    for (final MapEntry(key: at, :value) in found.entries)
      (at: at, value: value),
  ];
}

/// Round axis steps that cover [low] to [high], at most [most] + 1 of them.
List<double> axisTicks(double low, double high, {int most = 5}) {
  final span = high - low;
  if (span <= 0) {
    final room = low == 0 ? 1 : low.abs() * 0.05;
    return axisTicks(low - room, high + room, most: most);
  }
  var step = 1.0;
  while (step * most < span) {
    step *= 10;
  }
  while (step / 10 * most >= span) {
    step /= 10;
  }
  for (final part in [5, 2]) {
    if (step / part * most >= span) {
      step /= part;
      break;
    }
  }
  return [
    for (var i = (low / step).floor(); i <= (high / step).ceil(); i++) i * step,
  ];
}

/// Waist-to-hip ratio with the WHO thresholds of 0.85 for women and 0.90 for men.
WaistHip? waistToHip(Iterable<Reading> readings, {Day? birth, Sex? sex}) {
  final waist = latestReading(readings, MeasurementType.waist);
  final hip = latestReading(readings, MeasurementType.hip);
  if (waist == null || hip == null) return null;
  final ratio = waist.value / hip.value;
  final adult = birth != null && ageOn(Day.of(waist.at), birth) >= 18;
  return WaistHip(
    ratio,
    adult && sex != null ? ratio >= (sex == Sex.female ? 0.85 : 0.90) : null,
  );
}
