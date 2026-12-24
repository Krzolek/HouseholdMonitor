import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../data/database.dart';
import '../../domain/day.dart';
import '../../domain/stock.dart';
import '../../providers.dart';
import '../shared/format.dart';

/// What is known about one medicine's packages.
class Supply {
  Supply(this.medicine, Iterable<Box> boxes, this.forecast, this.today)
    : boxes = [
        for (final b in boxes)
          if (!b.empty) b,
      ],
      left = boxes.any((b) => b.amount != null)
          ? totalOf(boxes.where((b) => b.usableOn(today))) ??
                (amount: 0, unit: boxes.first.unit)
          : null;

  final Medicine medicine;

  /// Those with something in them, the one to use first in front.
  final List<Box> boxes;

  /// What has not expired. Null when stock is not followed.
  final Stock? left;
  final Forecast forecast;
  final Day today;

  /// Each date once, earliest first.
  List<Day> get expiryDates => {for (final b in boxes) ?b.expires}.toList();

  bool low(int warnDays) {
    final out = forecast.runsOut;
    return forecast.fewLeft ||
        (out != null && out.daysSince(today) <= warnDays);
  }

  bool isSoon(Day date, int warnDays) => date.daysSince(today) <= warnDays;
}

final boxesProvider = StreamProvider<Map<String, List<Box>>>(
  (ref) => ref.watch(repositoryProvider).watchBoxes(),
);

final suppliesProvider = Provider.autoDispose<List<Supply>>((ref) {
  final today = ref.watch(todayProvider);
  final medicines = ref.watch(medicinesProvider).value ?? const [];
  final plans = ref.watch(plansProvider).value ?? const [];
  final logs = ref.watch(logsProvider(today)).value ?? const [];
  final boxes = ref.watch(boxesProvider).value ?? const {};
  return [
    for (final m in medicines)
      Supply(
        m,
        boxes[m.id] ?? const [],
        Forecast.of(boxes[m.id] ?? const [], [
          for (final p in plans)
            if (p.medicineId == m.id)
              Use(
                p.schedule,
                end: p.endDate,
                recordedToday: {
                  for (final l in logs)
                    if (l.planId == p.id) l.slotId,
                },
              ),
        ], today),
        today,
      ),
  ];
});

extension SupplyTexts on BuildContext {
  /// Up to two decimals and no thousands separators, so it can be read back.
  String stockNumber(double amount) => amount
      .toStringAsFixed(2)
      .replaceFirst(RegExp(r'\.?0+$'), '')
      .replaceFirst('.', decimalSeparator);

  String stockText(Stock stock) =>
      '${stockNumber(stock.amount)} ${unitTextFor(stock.unit, stock.amount)}';

  /// `Runs out on …`, `None left` or `Few left`, whichever says most.
  String? lowText(Supply supply) {
    final left = supply.left;
    if (left == null) return null;
    final out = supply.forecast.runsOut;
    if (left.amount == 0) {
      return supply.boxes.any((b) => b.amount != null)
          ? l10n.onlyExpiredLeft
          : l10n.noneLeft;
    }
    if (out != null) return l10n.runsOutOn(dateText(out));
    return supply.forecast.fewLeft ? l10n.fewLeft : null;
  }

  String expiryText(Day date, Day today) => date < today
      ? l10n.expiredOn(dateText(date))
      : l10n.expiresOn(dateText(date));
}

/// Null [expires] means that it runs out.
typedef SupplyAlert = ({Supply supply, Day? expires});

/// When to remind about [supplies]: [warnDays], 3 and 1 days before one runs
/// out, and [warnDays] before and on the day one expires. At 10:00.
Map<DateTime, List<SupplyAlert>> supplyReminders(
  DateTime now,
  Iterable<Supply> supplies,
  int warnDays,
) {
  final found = <DateTime, List<SupplyAlert>>{};
  void add(Day day, Supply supply, [Day? expires]) {
    final at = day.at(10 * 60);
    if (at.isAfter(now)) {
      found.putIfAbsent(at, () => []).add((supply: supply, expires: expires));
    }
  }

  for (final s in supplies) {
    if (s.forecast.runsOut case final out?) {
      for (final before in {warnDays, 3, 1}) {
        if (before <= warnDays) add(out.addDays(-before), s);
      }
    }
    for (final date in s.expiryDates) {
      for (final before in {warnDays, 0}) {
        add(date.addDays(-before), s, date);
      }
    }
  }
  return found;
}
