import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../data/database.dart';
import '../../data/repository.dart';
import '../../domain/amount.dart';
import '../../domain/day.dart';
import '../../domain/schedule.dart';
import '../../providers.dart';
import '../shared/date_field.dart';
import '../shared/format.dart';
import '../shared/widgets.dart';
import '../today/dose_sheet.dart';
import 'bank_screen.dart';
import 'medicine_editor.dart';
import 'people_chips.dart';
import 'times_editor.dart';

/// Links a medicine to one or more people, or changes how one of them takes it
/// from today.
class PlanEditor extends ConsumerStatefulWidget {
  const PlanEditor({super.key, this.memberId, this.medicineId, this.plan});

  /// Chosen at first. Others can be added to a new plan.
  final String? memberId;
  final String? medicineId;
  final Plan? plan;

  @override
  ConsumerState<PlanEditor> createState() => _PlanEditorState();
}

class _PlanEditorState extends ConsumerState<PlanEditor> {
  final _form = GlobalKey<FormState>();
  final _amount = TextEditingController(text: '1');
  final _interval = TextEditingController(text: '2');
  final _gap = TextEditingController();
  final _max = TextEditingController();
  final _instructions = TextEditingController();
  late String? _medicineId = widget.plan?.medicineId;
  DoseUnit _unit = DoseUnit.tablet;
  bool _onDemand = false;
  Recurrence _recurrence = Recurrence.daily;
  Set<int> _weekdays = {};
  List<TimeRow> _times = [];
  late Day _start;
  late Day? _end = widget.plan?.endDate;
  bool _submitted = false;
  bool _ready = false;
  late final Set<String> _people = {?widget.plan?.memberId ?? widget.memberId};

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_ready) return;
    _ready = true;
    final plan = widget.plan;
    _start = plan?.schedule.start ?? ref.read(todayProvider);
    if (plan == null) {
      if (widget.medicineId case final id?) _use(id);
      return;
    }
    final r = plan.schedule.latest;
    final separator = context.decimalSeparator;
    _unit = r.unit;
    _onDemand = r.onDemand;
    _recurrence = r.recurrence;
    _weekdays = {...r.weekdays};
    _amount.text = r.onDemandAmount.format(decimalSeparator: separator);
    if (r.recurrence == Recurrence.interval) {
      _interval.text = '${r.intervalDays}';
    }
    final gap = r.minGapMinutes;
    if (gap != null) {
      _gap.text = Amount(gap, 60).format(decimalSeparator: separator);
    }
    _max.text = '${r.maxPerDay ?? ''}';
    _instructions.text = r.instructions;
    _times = [
      for (final s in r.slots)
        TimeRow(
          id: s.id,
          minutes: s.minutes,
          amount: s.amount.format(decimalSeparator: separator),
        ),
    ];
  }

  @override
  void dispose() {
    for (final c in [_amount, _interval, _gap, _max, _instructions]) {
      c.dispose();
    }
    super.dispose();
  }

  Future<void> _choose() async {
    final id = await openPage<String>(context, const MedicinePicker());
    if (id != null && mounted) await _use(id);
  }

  Future<void> _use(String id) async {
    final medicine = await ref.read(repositoryProvider).medicine(id);
    if (!mounted) return;
    setState(() {
      _medicineId = id;
      _unit = medicine.defaultUnit;
      _onDemand = medicine.defaultOnDemand;
      _amount.text = medicine.defaultAmount.format(
        decimalSeparator: context.decimalSeparator,
      );
      _times = rowsFor(medicine.defaultTimes, const [], _amount.text, newId);
    });
  }

  String? get _timesError =>
      _submitted && !_onDemand ? timesError(context, _times) : null;

  bool get _weekdaysMissing =>
      !_onDemand && _recurrence == Recurrence.weekdays && _weekdays.isEmpty;

  bool get _endInvalid => _end != null && _end! < _start;

  Future<void> _save() async {
    setState(() => _submitted = true);
    final valid = _form.currentState!.validate();
    if (!valid ||
        _medicineId == null ||
        _people.isEmpty ||
        _timesError != null ||
        _weekdaysMissing ||
        _endInvalid) {
      return showFirstError(_form);
    }
    final repo = ref.read(repositoryProvider);
    final old = widget.plan?.schedule;
    final today = Day.of(repo.clock());
    // Edits apply from today, or from the start if that is still to come.
    final from = old == null || old.latest.from > today ? _start : today;
    final interval = _recurrence == Recurrence.interval
        ? int.parse(_interval.text)
        : 1;
    final previous = old?.latest;
    final sameCycle =
        previous != null &&
        previous.recurrence == _recurrence &&
        previous.intervalDays == interval &&
        previous.from <= from;
    final gap = Amount.tryParse(_gap.text);
    final revision = Revision(
      from: from,
      anchor: sameCycle ? previous.anchor : from,
      unit: _unit,
      onDemand: _onDemand,
      recurrence: _recurrence,
      weekdays: _recurrence == Recurrence.weekdays ? _weekdays : const {},
      intervalDays: interval,
      slots: [
        if (!_onDemand)
          for (final row in _times)
            DoseSlot(id: row.id, minutes: row.minutes, amount: rowAmount(row)),
      ],
      onDemandAmount: _onDemand ? Amount.parse(_amount.text) : Amount.one,
      minGapMinutes: _onDemand && gap != null ? (gap.value * 60).round() : null,
      maxPerDay: _onDemand ? int.tryParse(_max.text) : null,
      instructions: _instructions.text.trim(),
    );
    await repo.db.transaction(() async {
      for (final memberId in _people) {
        await repo.savePlan(
          id: widget.plan?.id,
          memberId: memberId,
          medicineId: _medicineId!,
          schedule: old == null || old.start > today
              ? Schedule([revision])
              : old.revise(revision),
          endDate: _end,
        );
      }
    });
    if (mounted) Navigator.pop(context);
  }

  String? _optionalPositive(String? text) {
    final value = (text ?? '').trim();
    return value.isEmpty || Amount.tryParse(value) != null
        ? null
        : context.l10n.numberInvalid;
  }

  String? _wholeNumber(String? text, {required bool optional}) {
    final value = (text ?? '').trim();
    if (optional && value.isEmpty) return null;
    final n = int.tryParse(value);
    return n != null && n > 0 && n <= 366 ? null : context.l10n.numberInvalid;
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final plan = widget.plan;
    final medicine = ref.watch(medicineNamesProvider).value?[_medicineId];
    final members = ref.watch(membersProvider).value ?? const [];
    final started =
        plan != null && plan.schedule.start <= ref.watch(todayProvider);
    return Scaffold(
      appBar: AppBar(
        title: Text(plan == null ? l10n.addPlan : l10n.editPlan),
        actions: [
          if (plan != null)
            IconButton(
              tooltip: l10n.delete,
              icon: const Icon(Icons.delete_outline),
              onPressed: () async {
                final navigator = Navigator.of(context);
                if (await confirm(
                  context,
                  title: l10n.deletePlan,
                  body: l10n.deletePlanBody,
                )) {
                  await ref.read(repositoryProvider).deletePlan(plan.id);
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
            Card.outlined(
              child: ListTile(
                leading: medicine == null
                    ? const Icon(Icons.medication_outlined)
                    : MedicineIcon(medicine.kind),
                title: Text(medicine?.name ?? l10n.chooseMedicine),
                subtitle: _submitted && _medicineId == null
                    ? ErrorLine(l10n.required)
                    : null,
                trailing: plan == null ? const Icon(Icons.chevron_right) : null,
                onTap: plan == null ? _choose : null,
              ),
            ),
            if (plan == null &&
                _medicineId != null &&
                (members.length > 1 || widget.memberId == null))
              PeopleChips(
                members: members,
                selected: _people,
                onChanged: () => setState(() {}),
                already: {
                  for (final p in ref.watch(plansProvider).value ?? const [])
                    if (p.medicineId == _medicineId &&
                        (p.endDate == null ||
                            p.endDate! >= ref.watch(todayProvider)))
                      p.memberId,
                },
                error: _submitted && _people.isEmpty
                    ? l10n.chooseSomeone
                    : null,
              ),
            if (_medicineId != null) ...[
              if (started)
                Padding(
                  padding: const EdgeInsets.all(4),
                  child: Text(l10n.changesFromToday),
                ),
              const SizedBox(height: 12),
              OnDemandSwitch(
                value: _onDemand,
                onChanged: (v) => setState(() => _onDemand = v),
              ),
              const SizedBox(height: 16),
              AmountFields(
                amount: _amount,
                unit: _unit,
                showAmount: _onDemand,
                onUnit: (unit) => setState(() => _unit = unit),
              ),
              if (_onDemand) ..._onDemandFields() else ..._scheduleFields(),
              const SizedBox(height: 16),
              TextField(
                controller: _instructions,
                decoration: InputDecoration(labelText: l10n.instructions),
              ),
              const SizedBox(height: 16),
              DateField(
                label: l10n.startDate,
                value: _start,
                onChanged: started
                    ? null
                    : (day) => setState(() => _start = day ?? _start),
              ),
              const SizedBox(height: 16),
              DateField(
                label: l10n.endDate,
                value: _end,
                clearable: true,
                error: _endInvalid ? l10n.endBeforeStart : null,
                onChanged: (day) => setState(() => _end = day),
              ),
            ],
          ],
        ),
      ),
    );
  }

  List<Widget> _onDemandFields() => [
    const SizedBox(height: 16),
    TextFormField(
      controller: _gap,
      decoration: InputDecoration(labelText: context.l10n.minGap),
      validator: _optionalPositive,
    ),
    const SizedBox(height: 16),
    TextFormField(
      controller: _max,
      keyboardType: TextInputType.number,
      decoration: InputDecoration(
        labelText: context.l10n.maxPerDay,
        helperText: context.l10n.limitsHelp,
        helperMaxLines: 3,
      ),
      validator: (text) => _wholeNumber(text, optional: true),
    ),
  ];

  List<Widget> _scheduleFields() {
    final l10n = context.l10n;
    return [
      TimesEditor(
        rows: _times,
        error: _timesError,
        onTimes: (times) => setState(
          () => _times = rowsFor(
            times,
            _times,
            _times.firstOrNull?.amount.text ?? _amount.text,
            newId,
          ),
        ),
        onChanged: () => setState(() {}),
      ),
      const SizedBox(height: 16),
      DropdownButtonFormField<Recurrence>(
        initialValue: _recurrence,
        isExpanded: true,
        decoration: InputDecoration(labelText: l10n.repeat),
        items: [
          DropdownMenuItem(value: Recurrence.daily, child: Text(l10n.everyDay)),
          DropdownMenuItem(
            value: Recurrence.weekdays,
            child: Text(l10n.onWeekdays),
          ),
          DropdownMenuItem(
            value: Recurrence.interval,
            child: Text(l10n.everyNDays),
          ),
        ],
        onChanged: (r) => setState(() => _recurrence = r!),
      ),
      if (_recurrence == Recurrence.weekdays) ...[
        const SizedBox(height: 12),
        Wrap(
          spacing: 6,
          runSpacing: 6,
          children: [
            for (var d = 1; d <= 7; d++)
              FilterChip(
                label: Text(context.weekdayText(d)),
                selected: _weekdays.contains(d),
                onSelected: (on) =>
                    setState(() => on ? _weekdays.add(d) : _weekdays.remove(d)),
              ),
          ],
        ),
        if (_submitted && _weekdaysMissing) ErrorLine(l10n.needWeekday),
      ],
      if (_recurrence == Recurrence.interval) ...[
        const SizedBox(height: 16),
        TextFormField(
          controller: _interval,
          keyboardType: TextInputType.number,
          decoration: InputDecoration(labelText: l10n.intervalDays),
          validator: (text) => _wholeNumber(text, optional: false),
        ),
      ],
    ];
  }
}
