import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../data/database.dart';
import '../../data/files.dart';
import '../../domain/day.dart';
import '../../providers.dart';
import '../shared/date_field.dart';
import '../shared/format.dart';
import '../shared/widgets.dart';
import 'report_content.dart';
import 'report_pdf.dart';

/// Chooses a period and saves a PDF to take to a doctor.
class ReportScreen extends ConsumerStatefulWidget {
  const ReportScreen(this.member, {super.key});

  final Member member;

  @override
  ConsumerState<ReportScreen> createState() => _ReportScreenState();
}

class _ReportScreenState extends ConsumerState<ReportScreen> {
  late Day _to = ref.read(todayProvider);
  late Day _from = _to.addDays(-29);
  bool _measurements = true;
  bool _busy = false;

  Future<void> _save() async {
    setState(() => _busy = true);
    final repo = ref.read(repositoryProvider);
    final member = widget.member;
    try {
      final records = await repo.reportData(member.id, _from, _to);
      final regular = await rootBundle.load('assets/fonts/Roboto-Regular.ttf');
      final bold = await rootBundle.load('assets/fonts/Roboto-Bold.ttf');
      if (!mounted) return;
      final now = repo.clock();
      final content = ReportContent.of(
        context,
        member: member,
        plans: records.plans,
        logs: records.logs,
        medicines: records.medicines,
        measurements: _measurements ? records.measurements : null,
        from: _from,
        to: _to,
        now: now,
      );
      final pdf = await reportPdf(content, regular: regular, bold: bold);
      final name = member.name.replaceAll(RegExp(r'[\\/:*?"<>|\s]+'), '-');
      final saved = await ref
          .read(fileDialogsProvider)
          .saveBytes('$name-${Day.of(now)}.pdf', pdf, 'application/pdf');
      if (saved && mounted) showMessage(context, context.l10n.saved);
    } on Exception {
      if (mounted) showMessage(context, context.l10n.somethingWrong);
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final today = ref.watch(todayProvider);
    return Scaffold(
      appBar: AppBar(title: Text(l10n.report)),
      body: PageBody(
        children: [
          ListTile(
            contentPadding: const EdgeInsets.symmetric(horizontal: 4),
            leading: MemberAvatar(widget.member),
            title: Text(widget.member.name),
            subtitle: Text(l10n.reportHelp),
          ),
          SectionTitle(l10n.period),
          Wrap(
            spacing: 8,
            children: [
              for (final (text, from) in [
                (l10n.last30Days, today.addDays(-29)),
                (
                  l10n.range3Months,
                  Day(today.year, today.month - 3, today.day),
                ),
                (l10n.range1Year, Day(today.year - 1, today.month, today.day)),
              ])
                ChoiceChip(
                  label: Text(text),
                  selected: _from == from && _to == today,
                  onSelected: (_) => setState(() {
                    _from = from;
                    _to = today;
                  }),
                ),
            ],
          ),
          const SizedBox(height: 12),
          DateField(
            label: l10n.dateFrom,
            value: _from,
            last: _to,
            onChanged: (day) => setState(() => _from = day ?? _from),
          ),
          const SizedBox(height: 12),
          DateField(
            label: l10n.dateTo,
            value: _to,
            first: _from,
            last: today,
            onChanged: (day) => setState(() => _to = day ?? _to),
          ),
          SwitchListTile(
            contentPadding: const EdgeInsets.symmetric(horizontal: 4),
            title: Text(l10n.includeMeasurements),
            value: _measurements,
            onChanged: (on) => setState(() => _measurements = on),
          ),
          const SizedBox(height: 8),
          FilledButton.icon(
            onPressed: _busy ? null : _save,
            icon: const Icon(Icons.picture_as_pdf_outlined),
            label: Text(l10n.savePdf),
          ),
          const SizedBox(height: 8),
          Text(
            l10n.reportPrivate,
            style: Theme.of(context).textTheme.bodySmall,
          ),
        ],
      ),
    );
  }
}
