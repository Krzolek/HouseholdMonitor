import 'package:material_ui/material_ui.dart';

import '../../domain/amount.dart';
import '../shared/format.dart';
import '../shared/widgets.dart';
import '../today/dose_sheet.dart';

/// One editable time of day with its amount.
class TimeRow {
  TimeRow({required this.id, required this.minutes, required String amount})
    : amount = TextEditingController(text: amount);

  final String id;
  int minutes;
  final TextEditingController amount;
}

const _presets = {
  1: [8 * 60],
  2: [8 * 60, 20 * 60],
  3: [8 * 60, 14 * 60, 20 * 60],
  4: [8 * 60, 12 * 60, 16 * 60, 20 * 60],
};

/// Edits the times of day, each with its own amount when [withAmounts].
class TimesEditor extends StatelessWidget {
  const TimesEditor({
    super.key,
    required this.rows,
    required this.onTimes,
    required this.onChanged,
    this.withAmounts = true,
    this.error,
  });

  final List<TimeRow> rows;

  /// Replaces all times with a preset or adds one.
  final ValueChanged<List<int>> onTimes;
  final VoidCallback onChanged;
  final bool withAmounts;
  final String? error;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SectionTitle(l10n.timesOfDay),
        Wrap(
          spacing: 8,
          children: [
            for (final MapEntry(key: count, value: times) in _presets.entries)
              ActionChip(
                label: Text(l10n.timesPerDay(count)),
                onPressed: () => onTimes(times),
              ),
          ],
        ),
        const SizedBox(height: 8),
        for (final row in rows)
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 6),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              spacing: 12,
              children: [
                OutlinedButton.icon(
                  icon: const Icon(Icons.schedule),
                  label: Text(context.minutesText(row.minutes)),
                  onPressed: () async {
                    final picked = await pickMinutes(context, row.minutes);
                    if (picked == null) return;
                    row.minutes = picked;
                    onChanged();
                  },
                ),
                if (withAmounts)
                  Expanded(child: AmountField(row.amount))
                else
                  const Spacer(),
                IconButton(
                  tooltip: l10n.removeTime,
                  icon: const Icon(Icons.close),
                  onPressed: () {
                    rows.remove(row);
                    onChanged();
                  },
                ),
              ],
            ),
          ),
        TextButton.icon(
          icon: const Icon(Icons.add),
          label: Text(l10n.addTime),
          onPressed: () async {
            final picked = await pickMinutes(context, 12 * 60);
            if (picked != null) {
              onTimes([...rows.map((r) => r.minutes), picked]);
            }
          },
        ),
        if (error != null)
          Text(
            error!,
            style: TextStyle(color: Theme.of(context).colorScheme.error),
          ),
      ],
    );
  }
}

/// Rows for [times], keeping rows (and so slot ids) whose time is unchanged.
List<TimeRow> rowsFor(
  List<int> times,
  List<TimeRow> current,
  String amount,
  String Function() newId,
) {
  final free = [...current];
  return [
    for (final minutes in times)
      () {
        final i = free.indexWhere((r) => r.minutes == minutes);
        return i >= 0
            ? free.removeAt(i)
            : TimeRow(id: newId(), minutes: minutes, amount: amount);
      }(),
  ]..sort((a, b) => a.minutes.compareTo(b.minutes));
}

String? timesError(BuildContext context, List<TimeRow> rows) => rows.isEmpty
    ? context.l10n.needTime
    : {for (final r in rows) r.minutes}.length != rows.length
    ? context.l10n.duplicateTime
    : null;

Amount rowAmount(TimeRow row) => Amount.parse(row.amount.text);
