import 'amount.dart';
import 'day.dart';
import 'schedule.dart';

typedef Stock = ({double amount, DoseUnit unit});

/// Units that measure the same thing: volumes in ml, masses in µg.
const _volumes = {
  DoseUnit.ml: 1.0,
  DoseUnit.teaspoon: 5.0,
  DoseUnit.tablespoon: 15.0,
};
const _masses = {DoseUnit.mcg: 1.0, DoseUnit.mg: 1e3, DoseUnit.g: 1e6};

/// Null when the units cannot be compared, such as tablets and mg.
double? convertUnit(double amount, DoseUnit from, DoseUnit to) {
  if (from == to) return amount;
  for (final sizes in [_volumes, _masses]) {
    if ((sizes[from], sizes[to]) case (final a?, final b?)) {
      return amount * a / b;
    }
  }
  return null;
}

/// Reads an amount that may also be zero.
double? parseStock(String text) => RegExp(r'^\s*0+([.,]0+)?\s*$').hasMatch(text)
    ? 0
    : Amount.tryParse(text)?.value;

/// One box or bottle, and how much was in it at [countedAt].
class Box {
  const Box({
    required this.id,
    required this.amount,
    required this.unit,
    this.expires,
    required this.countedAt,
  });

  final String id;

  /// Null when only the expiry date is followed.
  final double? amount;
  final DoseUnit unit;
  final Day? expires;
  final DateTime countedAt;

  bool get empty => amount == 0;

  bool usableOn(Day day) => expires == null || expires! >= day;

  Box holding(double? amount) => Box(
    id: id,
    amount: amount,
    unit: unit,
    expires: expires,
    countedAt: countedAt,
  );
}

/// A dose that was taken.
typedef Taken = ({DateTime moment, double amount, DoseUnit unit});

/// Hides rounding, such as 1 - 3 × ⅓.
double _tidy(double amount) => amount < 1e-6 ? 0 : (amount * 1e6).round() / 1e6;

/// What is left in each of a medicine's [boxes], the one to use first in front.
///
/// Assumes that people finish the box that expires first. Every device works
/// this out from the same records, so they agree without syncing the result.
List<Box> leftIn(Iterable<Box> boxes, Iterable<Taken> doses) {
  final result = [...boxes]
    ..sort((a, b) {
      final (x, y) = (a.expires, b.expires);
      final byDate = x == null || y == null
          ? (x == null ? 1 : 0) - (y == null ? 1 : 0)
          : x.compareTo(y);
      if (byDate != 0) return byDate;
      final byCount = a.countedAt.compareTo(b.countedAt);
      return byCount != 0 ? byCount : a.id.compareTo(b.id);
    });
  final inOrder = [...doses]..sort((a, b) => a.moment.compareTo(b.moment));
  for (final dose in inOrder) {
    var need = dose.amount;
    final day = Day.of(dose.moment);
    // An expired box only when there is no other.
    for (final expired in [false, true]) {
      for (var i = 0; i < result.length && need > 0; i++) {
        final box = result[i];
        final has = box.amount;
        final wanted = convertUnit(need, dose.unit, box.unit);
        if (has == null ||
            wanted == null ||
            box.usableOn(day) == expired ||
            box.countedAt.isAfter(dose.moment)) {
          continue;
        }
        result[i] = box.holding(_tidy(has - wanted));
        need = wanted <= has
            ? 0
            : _tidy(convertUnit(wanted - has, box.unit, dose.unit)!);
      }
    }
  }
  return result;
}

/// The sum of counted boxes, or null when none is counted.
Stock? totalOf(Iterable<Box> boxes) {
  final counted = boxes.where((b) => b.amount != null);
  if (counted.isEmpty) return null;
  final unit = counted.first.unit;
  return (
    amount: _tidy(
      counted.fold(
        0,
        (sum, b) => sum + (convertUnit(b.amount!, b.unit, unit) ?? 0),
      ),
    ),
    unit: unit,
  );
}

/// One person's use of a medicine, as far as stock is concerned.
class Use {
  const Use(this.schedule, {this.end, this.recordedToday = const {}});

  final Schedule schedule;
  final Day? end;

  /// Slots already taken or skipped today.
  final Set<String?> recordedToday;
}

/// How long what is left will last.
class Forecast {
  const Forecast({this.runsOut, this.fewLeft = false, this.uncounted = false});

  /// [boxes] hold what is left now, the one to use first in front.
  factory Forecast.of(
    Iterable<Box> boxes,
    Iterable<Use> uses,
    Day today, {
    int horizon = 60,
  }) {
    final counted = [
      for (final b in boxes)
        if (b.amount != null) b,
    ];
    if (counted.isEmpty) return const Forecast();
    final stockUnit = counted.first.unit;
    final active = [
      for (final u in uses)
        if (u.end == null || u.end! >= today) u,
    ];
    double? inStockUnit(Amount amount, DoseUnit unit) =>
        convertUnit(amount.value, unit, stockUnit);
    var uncounted = false;
    var regular = false;
    var single = 0.0;
    for (final u in active) {
      final r = u.schedule.latest;
      if (inStockUnit(Amount.one, r.unit) == null) {
        uncounted = true;
      } else if (r.onDemand) {
        final dose = inStockUnit(r.onDemandAmount, r.unit)!;
        if (dose > single) single = dose;
      } else {
        regular = true;
      }
    }
    final left = [
      for (final b in counted) convertUnit(b.amount!, b.unit, stockUnit) ?? 0.0,
    ];
    Day? runsOut;
    for (var i = 0; i <= horizon && regular && runsOut == null; i++) {
      final day = today.addDays(i);
      var need = 0.0;
      for (final u in active) {
        for (final slot in u.schedule.slotsOn(day, end: u.end)) {
          if (i == 0 && u.recordedToday.contains(slot.id)) continue;
          need += inStockUnit(slot.amount, u.schedule.on(day)!.unit) ?? 0;
        }
      }
      for (var b = 0; b < left.length && need > 0; b++) {
        if (!counted[b].usableOn(day)) continue;
        final used = need < left[b] ? need : left[b];
        left[b] -= used;
        need -= used;
      }
      // Tolerates rounding, such as three times a third.
      if (need > 1e-6) runsOut = day;
    }
    final usable = totalOf(counted.where((b) => b.usableOn(today)))?.amount;
    return Forecast(
      runsOut: runsOut,
      fewLeft: single > 0 && (usable ?? 0) + 1e-6 < 3 * single,
      uncounted: uncounted,
    );
  }

  /// The first day without enough for every planned dose, leaving out boxes
  /// that expire before they are used.
  final Day? runsOut;

  /// Fewer than three doses of a medicine that is taken when needed.
  final bool fewLeft;

  /// Some doses use a unit that cannot be compared with the stock.
  final bool uncounted;
}
