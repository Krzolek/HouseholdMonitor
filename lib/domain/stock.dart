import 'amount.dart';
import 'day.dart';
import 'schedule.dart';

/// How much there was when someone last counted.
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

  factory Forecast.of(
    Stock left,
    Iterable<Use> uses,
    Day today, {
    int horizon = 60,
  }) {
    final active = [
      for (final u in uses)
        if (u.end == null || u.end! >= today) u,
    ];
    double? inStockUnit(Amount amount, DoseUnit unit) =>
        convertUnit(amount.value, unit, left.unit);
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
    Day? runsOut;
    var need = 0.0;
    for (var i = 0; i <= horizon && regular && runsOut == null; i++) {
      final day = today.addDays(i);
      for (final u in active) {
        for (final slot in u.schedule.slotsOn(day, end: u.end)) {
          if (i == 0 && u.recordedToday.contains(slot.id)) continue;
          need += inStockUnit(slot.amount, u.schedule.on(day)!.unit) ?? 0;
        }
      }
      // Tolerates rounding, such as three times a third.
      if (need > left.amount + 1e-6) runsOut = day;
    }
    return Forecast(
      runsOut: runsOut,
      fewLeft: single > 0 && left.amount + 1e-6 < 3 * single,
      uncounted: uncounted,
    );
  }

  /// The first day without enough for every planned dose.
  final Day? runsOut;

  /// Fewer than three doses of a medicine that is taken when needed.
  final bool fewLeft;

  /// Some doses use a unit that cannot be compared with the stock.
  final bool uncounted;
}
