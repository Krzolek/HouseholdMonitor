import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../data/database.dart';
import '../../domain/day.dart';
import '../../domain/stock.dart';
import '../../providers.dart';
import '../shared/format.dart';

/// What is known about one medicine's stock and expiry date.
class Supply {
  const Supply(this.medicine, this.left, this.forecast);

  final Medicine medicine;

  /// Null when stock is not followed.
  final Stock? left;
  final Forecast forecast;

  bool lowOn(Day today, int warnDays) {
    final out = forecast.runsOut;
    return forecast.fewLeft ||
        (out != null && out.daysSince(today) <= warnDays);
  }

  bool expiresSoon(Day today, int warnDays) {
    final date = medicine.expires;
    return date != null && date.daysSince(today) <= warnDays;
  }
}

final leftProvider = StreamProvider<Map<String, Stock>>(
  (ref) => ref.watch(repositoryProvider).watchLeft(),
);

final suppliesProvider = Provider.autoDispose<List<Supply>>((ref) {
  final today = ref.watch(todayProvider);
  final medicines = ref.watch(medicinesProvider).value ?? const [];
  final plans = ref.watch(plansProvider).value ?? const [];
  final logs = ref.watch(logsProvider(today)).value ?? const [];
  final left = ref.watch(leftProvider).value ?? const {};
  return [
    for (final m in medicines)
      Supply(
        m,
        left[m.id],
        left[m.id] == null
            ? const Forecast()
            : Forecast.of(left[m.id]!, [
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
    if (left.amount == 0) return l10n.noneLeft;
    if (out != null) return l10n.runsOutOn(dateText(out));
    return supply.forecast.fewLeft ? l10n.fewLeft : null;
  }

  String? expiryText(Supply supply, Day today) {
    final date = supply.medicine.expires;
    if (date == null) return null;
    return date < today
        ? l10n.expiredOn(dateText(date))
        : l10n.expiresOn(dateText(date));
  }
}

/// When to remind about [supplies]: [warnDays], 3 and 1 days before one runs
/// out, and [warnDays] before and on the day one expires. At 10:00.
Map<DateTime, List<({Supply supply, bool expiry})>> supplyReminders(
  DateTime now,
  Iterable<Supply> supplies,
  int warnDays,
) {
  final found = <DateTime, List<({Supply supply, bool expiry})>>{};
  void add(Day day, Supply supply, {required bool expiry}) {
    final at = day.at(10 * 60);
    if (at.isAfter(now)) {
      found.putIfAbsent(at, () => []).add((supply: supply, expiry: expiry));
    }
  }

  for (final s in supplies) {
    if (s.forecast.runsOut case final out?) {
      for (final before in {warnDays, 3, 1}) {
        if (before <= warnDays) add(out.addDays(-before), s, expiry: false);
      }
    }
    if (s.medicine.expires case final date?) {
      for (final before in {warnDays, 0}) {
        add(date.addDays(-before), s, expiry: true);
      }
    }
  }
  return found;
}
