import 'package:flutter/widgets.dart';

import '../../data/database.dart';
import '../../domain/body.dart';
import '../../domain/day.dart';
import '../../domain/schedule.dart';
import '../shared/format.dart';
import 'dose_summary.dart';

class ReportTable {
  const ReportTable(
    this.title,
    this.columns,
    this.rows, {
    required this.widths,
    this.note,
  });

  final String title;
  final List<String> columns;
  final List<List<String>> rows;

  /// Shares of the page's width.
  final List<double> widths;
  final String? note;
}

/// All text of a report, ready to be laid out.
class ReportContent {
  const ReportContent({
    required this.title,
    required this.facts,
    required this.tables,
    required this.none,
    required this.footer,
  });

  factory ReportContent.of(
    BuildContext context, {
    required Member member,
    required List<Plan> plans,
    required List<DoseLog> logs,
    required Map<String, Medicine> medicines,
    required List<Measurement>? measurements,
    required Day from,
    required Day to,
    required DateTime now,
  }) {
    final l10n = context.l10n;
    final today = Day.of(now);
    String name(String id) => medicines[id]?.name ?? '';
    int byName(String a, String b) =>
        name(a).toLowerCase().compareTo(name(b).toLowerCase());
    final current = [
      for (final p in plans)
        if (p.endDate == null || p.endDate! >= today) p,
    ]..sort((a, b) => byName(a.medicineId, b.medicineId));
    final doses = DoseSummary.of(plans, logs, from: from, to: to, now: now);
    final birth = member.birthDate;
    final byMoment = <DateTime, List<Measurement>>{};
    for (final m in measurements ?? const <Measurement>[]) {
      final day = Day.of(m.moment);
      if (day >= from && day <= to) {
        byMoment.putIfAbsent(m.moment, () => []).add(m);
      }
    }
    final bmi = bodyMassIndex([
      for (final m in measurements ?? const <Measurement>[])
        if (Day.of(m.moment) <= to) Reading(m.type, m.value, m.moment),
    ], birth: birth);
    return ReportContent(
      title: l10n.reportFor(member.name),
      facts: [
        if (birth != null)
          l10n.reportBorn(context.dateText(birth), ageOn(today, birth)),
        l10n.reportPeriod(context.dateText(from), context.dateText(to)),
        l10n.reportCreated(context.dateText(today)),
      ],
      none: l10n.none,
      footer: l10n.reportSource,
      tables: [
        ReportTable(
          l10n.currentMedicines,
          [l10n.medicineName, l10n.howTaken, l10n.since],
          widths: const [3, 5, 2],
          [
            for (final p in current)
              [
                name(p.medicineId),
                [
                  context.planText(p),
                  if (p.schedule.latest.instructions.isNotEmpty)
                    p.schedule.latest.instructions,
                ].join('\n'),
                context.dateText(p.schedule.start),
              ],
          ],
        ),
        ReportTable(
          l10n.regularDoses,
          [
            l10n.medicineName,
            l10n.planned,
            l10n.taken,
            l10n.skipped,
            l10n.notRecorded,
          ],
          widths: const [4, 2, 2, 2, 2],
          note: l10n.notRecordedHelp,
          [
            for (final id in doses.regular.keys.toList()..sort(byName))
              [
                name(id),
                '${doses.regular[id]!.planned}',
                '${doses.regular[id]!.taken}',
                '${doses.regular[id]!.skipped}',
                '${doses.regular[id]!.notRecorded}',
              ],
          ],
        ),
        ReportTable(
          l10n.exceptions,
          [l10n.dateLabel, l10n.medicineName, l10n.note],
          widths: const [3, 3, 5],
          [
            for (final (:log, :planned) in doses.exceptions)
              [
                context.momentText(log.moment),
                name(log.medicineId),
                [
                  if (log.status == DoseStatus.skipped)
                    l10n.skipped
                  else if (planned != null)
                    l10n.instead(
                      context.doseText(log.amount, log.unit),
                      context.doseText(planned, log.unit),
                    ),
                  if (log.note.isNotEmpty) log.note,
                ].join('. '),
              ],
          ],
        ),
        ReportTable(
          l10n.whenNeededDoses,
          [l10n.dateLabel, l10n.medicineName, l10n.amount, l10n.note],
          widths: const [3, 3, 2, 3],
          [
            for (final log in doses.onDemand)
              [
                context.momentText(log.moment),
                name(log.medicineId),
                context.doseText(log.amount, log.unit),
                log.note,
              ],
          ],
        ),
        if (measurements != null)
          ReportTable(
            l10n.measurements,
            [l10n.dateLabel, l10n.values],
            widths: const [3, 8],
            note: bmi == null
                ? null
                : '${l10n.bmi}: ${context.numberText(bmi.value, 1)}',
            [
              for (final at
                  in byMoment.keys.toList()..sort((a, b) => b.compareTo(a)))
                [
                  context.momentText(at),
                  [
                    for (final m
                        in byMoment[at]!
                          ..sort((a, b) => a.type.index - b.type.index))
                      '${context.measurementName(m.type)}: '
                          '${context.measurementText(m.type, m.value)}',
                  ].join(' · '),
                ],
            ],
          ),
      ],
    );
  }

  final String title;
  final List<String> facts;
  final List<ReportTable> tables;

  /// Stands in for an empty table.
  final String none;
  final String footer;
}
