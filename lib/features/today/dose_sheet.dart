import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../data/database.dart';
import '../../domain/amount.dart';
import '../../domain/day.dart';
import '../../domain/on_demand.dart';
import '../../domain/schedule.dart';
import '../../providers.dart';
import '../shared/format.dart';
import '../shared/giver_field.dart';
import '../shared/widgets.dart';

/// Records or corrects one dose with its own amount, time and note.
class DoseSheet extends ConsumerStatefulWidget {
  const DoseSheet({
    super.key,
    required this.plan,
    required this.revision,
    required this.day,
    required this.title,
    this.slot,
    this.log,
  });

  final Plan plan;
  final Revision revision;
  final Day day;
  final String title;
  final DoseSlot? slot;
  final DoseLog? log;

  static Future<void> show(BuildContext context, DoseSheet sheet) =>
      showModalBottomSheet<void>(
        context: context,
        isScrollControlled: true,
        useSafeArea: true,
        showDragHandle: true,
        builder: (_) => sheet,
      );

  @override
  ConsumerState<DoseSheet> createState() => _DoseSheetState();
}

class _DoseSheetState extends ConsumerState<DoseSheet> {
  final _form = GlobalKey<FormState>();
  late final _amount = TextEditingController();
  late String _giver =
      widget.log?.givenBy ?? ref.read(settingsProvider).giverName;
  late final _note = TextEditingController(text: widget.log?.note);
  late DoseUnit _unit = widget.log?.unit ?? widget.revision.unit;
  late int _minutes;

  /// The moment suggested when the sheet opened, to the second.
  DateTime? _suggested;
  bool _ready = false;

  @override
  void initState() {
    super.initState();
    final now = ref.read(repositoryProvider).clock();
    final suggested = _suggested =
        widget.log?.moment.toLocal() ??
        (Day.of(now) == widget.day ? now : null);
    _minutes = suggested != null
        ? suggested.hour * 60 + suggested.minute
        : widget.slot?.minutes ?? 12 * 60;
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_ready) return;
    _ready = true;
    final amount =
        widget.log?.amount ??
        widget.slot?.amount ??
        widget.revision.onDemandAmount;
    _amount.text = amount.format(decimalSeparator: context.decimalSeparator);
  }

  @override
  void dispose() {
    _amount.dispose();
    _note.dispose();
    super.dispose();
  }

  /// Keeps the exact suggested moment unless the time was changed.
  DateTime get _moment {
    final suggested = _suggested;
    if (suggested != null &&
        suggested.hour * 60 + suggested.minute == _minutes) {
      return suggested;
    }
    return widget.day.at(_minutes);
  }

  OnDemandCheck _check(List<DoseLog> taken) => OnDemandCheck.at(
    _moment,
    [
      for (final l in taken)
        if (l.id != widget.log?.id &&
            l.memberId == widget.plan.memberId &&
            l.medicineId == widget.plan.medicineId)
          l.moment,
    ],
    minGapMinutes: widget.revision.minGapMinutes,
    maxPerDay: widget.revision.maxPerDay,
  );

  Future<void> _save(DoseStatus status) async {
    if (!_form.currentState!.validate()) return;
    await ref
        .read(repositoryProvider)
        .recordDose(
          id: widget.log?.id,
          plan: widget.plan,
          slotId: widget.log?.slotId ?? widget.slot?.id,
          day: widget.day,
          status: status,
          amount: Amount.parse(_amount.text),
          unit: _unit,
          moment: _moment,
          givenBy: _giver,
          note: _note.text.trim(),
        );
    if (mounted) Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final now = ref.watch(nowProvider);
    final inFuture = _moment.isAfter(now.add(const Duration(minutes: 1)));
    final taken = ref.watch(takenProvider(widget.day)).value ?? const [];
    final check = _check(taken);
    final onDemand = widget.slot == null && widget.log?.slotId == null;
    return SingleChildScrollView(
      padding: EdgeInsets.fromLTRB(
        20,
        0,
        20,
        20 + MediaQuery.viewInsetsOf(context).bottom,
      ),
      child: Form(
        key: _form,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          spacing: 14,
          children: [
            Text(widget.title, style: Theme.of(context).textTheme.titleLarge),
            AmountFields(
              amount: _amount,
              unit: _unit,
              onUnit: (unit) => setState(() => _unit = unit),
            ),
            ListTile(
              contentPadding: EdgeInsets.zero,
              leading: const Icon(Icons.schedule),
              title: Text(l10n.time),
              subtitle: inFuture
                  ? Text(
                      l10n.timeInFuture,
                      style: TextStyle(
                        color: Theme.of(context).colorScheme.error,
                      ),
                    )
                  : null,
              trailing: OutlinedButton(
                onPressed: () async {
                  final picked = await pickMinutes(context, _minutes);
                  if (picked != null && mounted) {
                    setState(() => _minutes = picked);
                  }
                },
                child: Text(context.minutesText(_minutes)),
              ),
            ),
            GiverField(
              label: l10n.givenBy,
              value: _giver,
              onChanged: (name) => setState(() => _giver = name),
            ),
            TextField(
              controller: _note,
              decoration: InputDecoration(labelText: l10n.note),
            ),
            if (onDemand && !check.ok) LimitWarning(check),
            FilledButton(
              onPressed: inFuture ? null : () => _save(DoseStatus.taken),
              child: Text(
                onDemand && !check.ok
                    ? l10n.recordAnyway
                    : onDemand
                    ? l10n.save
                    : l10n.taken,
              ),
            ),
            if (!onDemand)
              OutlinedButton(
                onPressed: () => _save(DoseStatus.skipped),
                child: Text(l10n.skipped),
              ),
          ],
        ),
      ),
    );
  }
}

class LimitWarning extends StatelessWidget {
  const LimitWarning(this.check, {super.key});

  final OnDemandCheck check;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final soon = check.tooSoonUntil;
    final limit = check.limitReachedUntil;
    return Card.filled(
      margin: EdgeInsets.zero,
      color: colors.errorContainer,
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Row(
          spacing: 12,
          children: [
            Icon(Icons.warning_amber, color: colors.onErrorContainer),
            Expanded(
              child: Text(
                [
                  if (soon != null)
                    context.l10n.warnTooSoon(context.momentText(soon)),
                  if (limit != null)
                    context.l10n.warnLimit(context.momentText(limit)),
                ].join('\n'),
                style: TextStyle(color: colors.onErrorContainer),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// An amount next to its unit.
class AmountFields extends StatelessWidget {
  const AmountFields({
    super.key,
    required this.amount,
    required this.unit,
    required this.onUnit,
    this.showAmount = true,
  });

  final TextEditingController amount;
  final DoseUnit unit;
  final ValueChanged<DoseUnit> onUnit;
  final bool showAmount;

  @override
  Widget build(BuildContext context) => Row(
    crossAxisAlignment: CrossAxisAlignment.start,
    spacing: 12,
    children: [
      if (showAmount) Expanded(flex: 2, child: AmountField(amount)),
      Expanded(
        flex: 3,
        child: UnitField(unit: unit, onUnit: onUnit),
      ),
    ],
  );
}

class UnitField extends StatelessWidget {
  const UnitField({super.key, required this.unit, required this.onUnit});

  final DoseUnit unit;
  final ValueChanged<DoseUnit> onUnit;

  @override
  Widget build(BuildContext context) => DropdownButtonFormField<DoseUnit>(
    initialValue: unit,
    isExpanded: true,
    decoration: InputDecoration(labelText: context.l10n.unit),
    items: [
      for (final u in DoseUnit.values)
        DropdownMenuItem(
          value: u,
          child: Text(
            context.unitText(u, Amount.one),
            overflow: TextOverflow.ellipsis,
          ),
        ),
    ],
    onChanged: (u) => onUnit(u!),
  );
}

class AmountField extends StatelessWidget {
  const AmountField(this.controller, {super.key});

  final TextEditingController controller;

  @override
  Widget build(BuildContext context) => TextFormField(
    controller: controller,
    // A plain keyboard, because number keyboards often lack "/".
    decoration: InputDecoration(
      labelText: context.l10n.amount,
      errorMaxLines: 3,
    ),
    validator: (text) =>
        Amount.tryParse(text ?? '') == null ? context.l10n.amountInvalid : null,
  );
}
