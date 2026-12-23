import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';

import '../../data/database.dart';
import '../../domain/amount.dart';
import '../../domain/body.dart';
import '../../domain/day.dart';
import '../../domain/schedule.dart';
import '../../l10n/app_localizations.dart';

extension Texts on BuildContext {
  AppLocalizations get l10n => AppLocalizations.of(this);

  String get _locale => Localizations.localeOf(this).toLanguageTag();

  String get decimalSeparator =>
      NumberFormat.decimalPattern(_locale).symbols.DECIMAL_SEP;

  String minutesText(int minutes) =>
      MaterialLocalizations.of(this).formatTimeOfDay(
        TimeOfDay(hour: minutes ~/ 60, minute: minutes % 60),
        alwaysUse24HourFormat: MediaQuery.alwaysUse24HourFormatOf(this),
      );

  String timeText(DateTime moment) {
    final local = moment.toLocal();
    return minutesText(local.hour * 60 + local.minute);
  }

  String dateText(Day day) => DateFormat.yMMMd(_locale).format(day.at(0));

  /// `Today`, `Yesterday`, `Tomorrow` or `Wed, 23 Dec`.
  String dayTitle(Day day, Day today) => switch (day.daysSince(today)) {
    0 => l10n.today,
    -1 => l10n.yesterday,
    1 => l10n.tomorrow,
    _ => DateFormat.MMMEd(_locale).format(day.at(0)),
  };

  String weekdayText(int weekday) =>
      DateFormat.E(_locale)
          .format(Day(2024, 1, weekday).at(0)); // 1 January 2024 was a Monday.

  String momentText(DateTime moment) =>
      '${dateText(Day.of(moment))}, ${timeText(moment)}';

  String numberText(double value, int decimals) =>
      NumberFormat.decimalPatternDigits(
        locale: _locale,
        decimalDigits: decimals,
      ).format(value);

  String unitText(DoseUnit unit, Amount amount) =>
      unitTextFor(unit, amount.value);

  String unitTextFor(DoseUnit unit, double amount) {
    // English says "½ tablet", which its plural rule alone would not give.
    final n = _locale.startsWith('en') && amount > 0 && amount < 1 ? 1 : amount;
    return switch (unit) {
      DoseUnit.tablet => l10n.unitTablet(n),
      DoseUnit.capsule => l10n.unitCapsule(n),
      DoseUnit.ml => l10n.unitMl(n),
      DoseUnit.teaspoon => l10n.unitTeaspoon(n),
      DoseUnit.tablespoon => l10n.unitTablespoon(n),
      DoseUnit.drop => l10n.unitDrop(n),
      DoseUnit.sachet => l10n.unitSachet(n),
      DoseUnit.puff => l10n.unitPuff(n),
      DoseUnit.ampoule => l10n.unitAmpoule(n),
      DoseUnit.suppository => l10n.unitSuppository(n),
      DoseUnit.mg => l10n.unitMg(n),
      DoseUnit.g => l10n.unitG(n),
      DoseUnit.mcg => l10n.unitMcg(n),
      DoseUnit.iu => l10n.unitIu(n),
      DoseUnit.piece => l10n.unitPiece(n),
    };
  }

  String doseText(Amount amount, DoseUnit unit) =>
      '${amount.format(decimalSeparator: decimalSeparator)} '
      '${unitText(unit, amount)}';

  String agoText(Duration ago) => ago.inHours < 1
      ? l10n.agoMinutes(ago.inMinutes)
      : ago.inHours < 48
      ? l10n.agoHours(ago.inHours, ago.inMinutes % 60)
      : l10n.agoDays(ago.inDays);

  String measurementName(MeasurementType type) => switch (type) {
    MeasurementType.weight => l10n.mWeight,
    MeasurementType.height => l10n.mHeight,
    MeasurementType.waist => l10n.mWaist,
    MeasurementType.hip => l10n.mHip,
    MeasurementType.chest => l10n.mChest,
    MeasurementType.neck => l10n.mNeck,
    MeasurementType.arm => l10n.mArm,
    MeasurementType.thigh => l10n.mThigh,
    MeasurementType.calf => l10n.mCalf,
    MeasurementType.head => l10n.mHead,
    MeasurementType.bodyFat => l10n.mBodyFat,
    MeasurementType.temperature => l10n.mTemperature,
    MeasurementType.systolic => l10n.mSystolic,
    MeasurementType.diastolic => l10n.mDiastolic,
    MeasurementType.pulse => l10n.mPulse,
  };

  String measurementText(MeasurementType type, double value) =>
      '${numberText(value, type.decimals)} ${type.unit}';

  /// One line describing a plan, such as `1 tablet · 08:00, 20:00 · Every day`.
  String planText(Plan plan) {
    final r = plan.schedule.latest;
    final amounts = {for (final s in r.slots) s.amount};
    final end = plan.endDate;
    return [
      if (r.onDemand) ...[
        l10n.onDemand,
        doseText(r.onDemandAmount, r.unit),
      ] else ...[
        if (amounts.length == 1) ...[
          doseText(amounts.single, r.unit),
          r.slots.map((s) => minutesText(s.minutes)).join(', '),
        ] else
          r.slots
              .map(
                (s) =>
                    '${minutesText(s.minutes)} ${doseText(s.amount, r.unit)}',
              )
              .join(', '),
        switch (r.recurrence) {
          Recurrence.daily => l10n.everyDay,
          Recurrence.weekdays =>
            (r.weekdays.toList()..sort()).map(weekdayText).join(' '),
          Recurrence.interval => l10n.everyDays(r.intervalDays),
        },
      ],
      if (end != null) l10n.until(dateText(end)),
    ].join(' · ');
  }
}

/// Reads `72.5` and `72,5`.
double? parseNumber(String text) =>
    double.tryParse(text.trim().replaceAll(',', '.'));
