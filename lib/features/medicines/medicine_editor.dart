import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import 'package:drift/drift.dart' show Value;

import '../../data/database.dart';
import '../../data/repository.dart';
import '../../domain/amount.dart';
import '../../domain/day.dart';
import '../../domain/schedule.dart';
import '../../domain/stock.dart';
import '../../providers.dart';
import '../shared/date_field.dart';
import '../shared/format.dart';
import '../shared/widgets.dart';
import '../today/dose_sheet.dart';
import 'name_field.dart';
import 'supply.dart';
import 'times_editor.dart';

/// Adds or edits a bank entry. Returns its id when saved.
class MedicineEditor extends ConsumerStatefulWidget {
  const MedicineEditor({super.key, this.medicine});

  final Medicine? medicine;

  @override
  ConsumerState<MedicineEditor> createState() => _MedicineEditorState();
}

class _MedicineEditorState extends ConsumerState<MedicineEditor> {
  final _form = GlobalKey<FormState>();
  late final _name = TextEditingController(text: widget.medicine?.name);
  late final _note = TextEditingController(text: widget.medicine?.note);
  late final _amount = TextEditingController(
    text: (widget.medicine?.defaultAmount ?? Amount.one).format(),
  );
  late MedicineKind _kind = widget.medicine?.kind ?? MedicineKind.medicine;
  late DoseUnit _unit = widget.medicine?.defaultUnit ?? DoseUnit.tablet;
  late bool _onDemand = widget.medicine?.defaultOnDemand ?? false;
  late List<TimeRow> _times = rowsFor(
    widget.medicine?.defaultTimes ?? const [8 * 60],
    const [],
    '1',
    newId,
  );
  String? _timesError;

  final _stock = TextEditingController();
  late DoseUnit? _stockUnit = widget.medicine?.stockUnit;
  late Day? _expires = widget.medicine?.expires;

  /// What the stock fields showed at first. Unchanged fields are not saved,
  /// so that doses recorded meanwhile are not lost.
  (String, DoseUnit?)? _shownStock;

  @override
  void initState() {
    super.initState();
    _loadStock();
  }

  Future<void> _loadStock() async {
    final id = widget.medicine?.id;
    final left = id == null
        ? null
        : (await ref.read(repositoryProvider).left())[id];
    if (!mounted) return;
    setState(() {
      if (left != null) {
        _stock.text = context.stockNumber(left.amount);
        _stockUnit = left.unit;
      }
      _shownStock = (_stock.text, _stockUnit);
    });
  }

  /// Adds a new package to what is left.
  Future<void> _addPackage() async {
    final added = await showDialog<double>(
      context: context,
      builder: (_) =>
          _PackageDialog(unit: context.unitTextFor(_stockUnit ?? _unit, 5)),
    );
    if (added == null || !mounted) return;
    final now = parseStock(_stock.text) ?? 0;
    setState(() => _stock.text = context.stockNumber(now + added));
  }

  @override
  void dispose() {
    _name.dispose();
    _stock.dispose();
    _note.dispose();
    _amount.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    setState(
      () => _timesError = _onDemand ? null : timesError(context, _times),
    );
    if (!_form.currentState!.validate() || _timesError != null) {
      return showFirstError(_form);
    }
    final amount = parseStock(_stock.text);
    final stockChanged =
        _shownStock != null && _shownStock != (_stock.text, _stockUnit);
    final id = await ref
        .read(repositoryProvider)
        .saveMedicine(
          id: widget.medicine?.id,
          name: _name.text.trim(),
          kind: _kind,
          note: _note.text.trim(),
          amount: Amount.parse(_amount.text),
          unit: _unit,
          onDemand: _onDemand,
          times: _onDemand ? const [] : [for (final r in _times) r.minutes],
          stock: stockChanged
              ? Value(
                  amount == null
                      ? null
                      : (amount: amount, unit: _stockUnit ?? _unit),
                )
              : const Value.absent(),
          expires: Value(_expires),
        );
    if (mounted) Navigator.pop(context, id);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final medicine = widget.medicine;
    return Scaffold(
      appBar: AppBar(
        title: Text(medicine == null ? l10n.addMedicine : l10n.editMedicine),
        actions: [
          if (medicine != null)
            IconButton(
              tooltip: l10n.delete,
              icon: const Icon(Icons.delete_outline),
              onPressed: () async {
                final navigator = Navigator.of(context);
                if (await confirm(
                  context,
                  title: l10n.deleteMedicine(medicine.name),
                  body: l10n.deleteMedicineBody,
                )) {
                  await ref
                      .read(repositoryProvider)
                      .deleteMedicine(medicine.id);
                  navigator.pop();
                }
              },
            ),
          TextButton(onPressed: _save, child: Text(l10n.save)),
        ],
      ),
      body: Form(
        key: _form,
        child: PageBody(
          form: true,
          children: [
            const SizedBox(height: 8),
            MedicineNameField(
              controller: _name,
              autofocus: medicine == null,
              onHint: (hint) => setState(() => _kind = hint.kind),
            ),
            const SizedBox(height: 16),
            SegmentedButton<MedicineKind>(
              segments: [
                ButtonSegment(
                  value: MedicineKind.medicine,
                  label: Text(l10n.medicine),
                ),
                ButtonSegment(
                  value: MedicineKind.supplement,
                  label: Text(l10n.supplement),
                ),
              ],
              selected: {_kind},
              onSelectionChanged: (s) => setState(() => _kind = s.single),
            ),
            const SizedBox(height: 16),
            TextField(
              controller: _note,
              decoration: InputDecoration(labelText: l10n.note),
            ),
            SectionTitle(l10n.defaultDose),
            Text(l10n.defaultDoseHelp),
            const SizedBox(height: 12),
            AmountFields(
              amount: _amount,
              unit: _unit,
              onUnit: (unit) => setState(() => _unit = unit),
            ),
            const SizedBox(height: 16),
            OnDemandSwitch(
              value: _onDemand,
              onChanged: (v) => setState(() => _onDemand = v),
            ),
            if (!_onDemand)
              TimesEditor(
                rows: _times,
                withAmounts: false,
                error: _timesError,
                onTimes: (times) =>
                    setState(() => _times = rowsFor(times, _times, '1', newId)),
                onChanged: () => setState(() {}),
              ),
            SectionTitle(l10n.stockTitle),
            Text(l10n.stockHelp),
            const SizedBox(height: 12),
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              spacing: 12,
              children: [
                Expanded(
                  flex: 2,
                  child: TextFormField(
                    controller: _stock,
                    enabled: _shownStock != null,
                    decoration: InputDecoration(
                      labelText: l10n.stockNow,
                      errorMaxLines: 3,
                    ),
                    validator: (text) =>
                        (text ?? '').trim().isEmpty || parseStock(text!) != null
                        ? null
                        : l10n.amountInvalid,
                  ),
                ),
                Expanded(
                  flex: 3,
                  child: UnitField(
                    key: ValueKey(_stockUnit ?? _unit),
                    unit: _stockUnit ?? _unit,
                    onUnit: (unit) => setState(() => _stockUnit = unit),
                  ),
                ),
              ],
            ),
            Align(
              alignment: AlignmentDirectional.centerStart,
              child: TextButton.icon(
                onPressed: _shownStock == null ? null : _addPackage,
                icon: const Icon(Icons.add),
                label: Text(l10n.addPackage),
              ),
            ),
            const SizedBox(height: 8),
            DateField(
              label: l10n.expiryDate,
              value: _expires,
              clearable: true,
              onChanged: (day) => setState(() => _expires = day),
            ),
            const SizedBox(height: 4),
            Text(l10n.expiryHelp, style: Theme.of(context).textTheme.bodySmall),
          ],
        ),
      ),
    );
  }
}

class _PackageDialog extends StatefulWidget {
  const _PackageDialog({required this.unit});

  final String unit;

  @override
  State<_PackageDialog> createState() => _PackageDialogState();
}

class _PackageDialogState extends State<_PackageDialog> {
  final _form = GlobalKey<FormState>();
  final _amount = TextEditingController();

  @override
  void dispose() {
    _amount.dispose();
    super.dispose();
  }

  void _done() {
    if (!_form.currentState!.validate()) return;
    Navigator.pop(context, Amount.parse(_amount.text).value);
  }

  @override
  Widget build(BuildContext context) => AlertDialog(
    title: Text(context.l10n.addPackage),
    content: Form(
      key: _form,
      child: TextFormField(
        controller: _amount,
        autofocus: true,
        decoration: InputDecoration(
          labelText: context.l10n.packageAmount,
          suffixText: widget.unit,
          errorMaxLines: 3,
        ),
        validator: (text) => Amount.tryParse(text ?? '') == null
            ? context.l10n.amountInvalid
            : null,
        onFieldSubmitted: (_) => _done(),
      ),
    ),
    actions: [
      TextButton(
        onPressed: () => Navigator.pop(context),
        child: Text(context.l10n.cancel),
      ),
      FilledButton(onPressed: _done, child: Text(context.l10n.add)),
    ],
  );
}

class OnDemandSwitch extends StatelessWidget {
  const OnDemandSwitch({
    super.key,
    required this.value,
    required this.onChanged,
  });

  final bool value;
  final ValueChanged<bool> onChanged;

  @override
  Widget build(BuildContext context) => SegmentedButton<bool>(
    segments: [
      ButtonSegment(value: false, label: Text(context.l10n.modeScheduled)),
      ButtonSegment(value: true, label: Text(context.l10n.onDemand)),
    ],
    selected: {value},
    onSelectionChanged: (s) => onChanged(s.single),
  );
}
