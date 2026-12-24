import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../data/database.dart';
import '../../data/repository.dart';
import '../../domain/amount.dart';
import '../../domain/day.dart';
import '../../domain/schedule.dart';
import '../../providers.dart';
import '../shared/format.dart';
import '../shared/widgets.dart';
import '../today/dose_sheet.dart';
import 'name_field.dart';
import 'packages_editor.dart';
import 'people_chips.dart';
import 'times_editor.dart';

/// Adds or edits a bank entry. Returns its id when saved.
class MedicineEditor extends ConsumerStatefulWidget {
  const MedicineEditor({super.key, this.medicine, this.askWho = false});

  final Medicine? medicine;

  /// Also offers to link a new medicine to people at once.
  final bool askWho;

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

  final Set<String> _people = {};
  PackageChanges? _packages;

  @override
  void initState() {
    super.initState();
    _loadPackages();
  }

  Future<void> _loadPackages() async {
    final id = widget.medicine?.id;
    final boxes = id == null
        ? null
        : (await ref.read(repositoryProvider).boxes())[id];
    if (!mounted) return;
    setState(
      () => _packages = PackageChanges([
        for (final b in boxes ?? const [])
          if (!b.empty) b,
      ]),
    );
  }

  @override
  void dispose() {
    _name.dispose();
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
    final repo = ref.read(repositoryProvider);
    final id = await repo.db.transaction(() async {
      final id = await repo.saveMedicine(
        id: widget.medicine?.id,
        name: _name.text.trim(),
        kind: _kind,
        note: _note.text.trim(),
        amount: Amount.parse(_amount.text),
        unit: _unit,
        onDemand: _onDemand,
        times: _onDemand ? const [] : [for (final r in _times) r.minutes],
      );
      await _packages?.save(repo, id);
      for (final memberId in _people) {
        await repo.savePlan(
          memberId: memberId,
          medicineId: id,
          schedule: Schedule([
            Revision(
              from: Day.of(repo.clock()),
              unit: _unit,
              onDemand: _onDemand,
              onDemandAmount: _onDemand
                  ? Amount.parse(_amount.text)
                  : Amount.one,
              slots: [
                if (!_onDemand)
                  for (final r in _times)
                    DoseSlot(
                      id: r.id,
                      minutes: r.minutes,
                      amount: Amount.parse(_amount.text),
                    ),
              ],
            ),
          ]),
        );
      }
      return id;
    });
    if (mounted) Navigator.pop(context, id);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final medicine = widget.medicine;
    final members = ref.watch(membersProvider).value ?? const [];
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
            if (widget.askWho && members.isNotEmpty) ...[
              PeopleChips(
                members: members,
                selected: _people,
                onChanged: () => setState(() {}),
              ),
              const SizedBox(height: 4),
              Text(
                l10n.whoTakesHelp,
                style: Theme.of(context).textTheme.bodySmall,
              ),
            ],
            SectionTitle(l10n.stockTitle),
            PackagesEditor(
              changes: _packages,
              defaultUnit: _unit,
              today: ref.watch(todayProvider),
              onChanged: () => setState(() {}),
            ),
          ],
        ),
      ),
    );
  }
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
