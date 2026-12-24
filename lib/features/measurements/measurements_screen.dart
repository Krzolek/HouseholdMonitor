import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../data/database.dart';
import '../../domain/body.dart';
import '../../domain/day.dart';
import '../../providers.dart';
import '../members/member_editor.dart';
import '../shared/format.dart';
import '../shared/widgets.dart';
import '../today/today_screen.dart';
import 'measurement_chart.dart';

class MeasurementsScreen extends ConsumerWidget {
  const MeasurementsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final members = ref.watch(membersProvider).value ?? const [];
    final chosen = ref.watch(settingsProvider).memberId;
    final member = members.isEmpty
        ? null
        : members.firstWhere(
            (m) => m.id == chosen,
            orElse: () => members.first,
          );
    return Scaffold(
      appBar: AppBar(
        title: Text(l10n.measurements),
        actions: [
          if (member != null)
            IconButton(
              tooltip: l10n.chooseMeasurements,
              icon: const Icon(Icons.checklist),
              onPressed: () => showDialog<void>(
                context: context,
                builder: (_) => _TrackedDialog(member),
              ),
            ),
        ],
      ),
      body: PageBody(
        children: member == null
            ? [
                EmptyHint(
                  text: l10n.noPeople,
                  action: l10n.addPerson,
                  onAction: () => openPage(context, const MemberEditor()),
                ),
              ]
            : [
                if (members.length > 1)
                  MemberChips(
                    members: members,
                    selected: member.id,
                    onSelected: (id) => ref
                        .read(settingsProvider.notifier)
                        .change((v) => v.copyWith(memberId: () => id)),
                  ),
                _MemberMeasurements(member, key: ValueKey(member.id)),
              ],
      ),
    );
  }
}

class _MemberMeasurements extends ConsumerWidget {
  const _MemberMeasurements(this.member, {super.key});

  final Member member;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final all = ref.watch(measurementsProvider(member.id)).value;
    if (all == null) return const Center(child: CircularProgressIndicator());
    final readings = [for (final m in all) Reading(m.type, m.value, m.moment)];
    final shown = [
      for (final m in all)
        if (member.tracked.contains(m.type)) m,
    ];
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const SizedBox(height: 8),
        _Summary(member, readings),
        SectionTitle(l10n.enterMeasurements),
        _EntryForm(member: member, readings: readings),
        MeasurementChart(member: member, readings: readings),
        SectionTitle(l10n.history),
        if (shown.isEmpty) Text(l10n.noMeasurements),
        for (final m in shown)
          ListTile(
            contentPadding: const EdgeInsets.symmetric(horizontal: 4),
            title: Text(
              '${context.measurementName(m.type)}: '
              '${context.measurementText(m.type, m.value)}',
            ),
            subtitle: Text(context.momentText(m.moment)),
            onTap: () => showDialog<void>(
              context: context,
              builder: (_) => _EditDialog(m),
            ),
            trailing: IconButton(
              tooltip: l10n.delete,
              icon: const Icon(Icons.delete_outline),
              onPressed: () async {
                if (await confirm(context, title: l10n.deleteEntry)) {
                  await ref.read(repositoryProvider).deleteMeasurement(m.id);
                }
              },
            ),
          ),
      ],
    );
  }
}

/// BMI and waist-to-hip ratio from the newest values.
class _Summary extends StatelessWidget {
  const _Summary(this.member, this.readings);

  final Member member;
  final List<Reading> readings;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final bmi = bodyMassIndex(readings, birth: member.birthDate);
    final ratio = waistToHip(
      readings,
      birth: member.birthDate,
      sex: member.sex,
    );
    final tracksRatio = member.tracked.containsAll({
      MeasurementType.waist,
      MeasurementType.hip,
    });
    return Card.filled(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          spacing: 12,
          children: [
            _SummaryLine(
              label: l10n.bmi,
              value: bmi == null ? null : context.numberText(bmi.value, 1),
              detail: bmi == null
                  ? l10n.bmiMissing
                  : switch (bmi.category) {
                      null => l10n.adultsOnly,
                      BmiCategory.underweight => l10n.bmiUnderweight,
                      BmiCategory.normal => l10n.bmiNormal,
                      BmiCategory.overweight => l10n.bmiOverweight,
                      BmiCategory.obese => l10n.bmiObese,
                    },
            ),
            if (tracksRatio)
              _SummaryLine(
                label: l10n.waistHip,
                value: ratio == null
                    ? null
                    : context.numberText(ratio.ratio, 2),
                detail: ratio == null
                    ? l10n.waistHipMissing
                    : switch (ratio.increasedRisk) {
                        null => null,
                        true => l10n.whrIncreased,
                        false => l10n.whrNormal,
                      },
              ),
          ],
        ),
      ),
    );
  }
}

class _SummaryLine extends StatelessWidget {
  const _SummaryLine({required this.label, this.value, this.detail});

  final String label;
  final String? value;
  final String? detail;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    return MergeSemantics(
      child: Row(
        spacing: 12,
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(label, style: text.titleSmall),
                if (detail != null) Text(detail!, style: text.bodySmall),
              ],
            ),
          ),
          Text(value ?? '–', style: text.headlineSmall),
        ],
      ),
    );
  }
}

String? _validate(BuildContext context, MeasurementType type, String? text) {
  final value = parseNumber(text ?? '');
  return value != null && value >= type.min && value <= type.max
      ? null
      : context.l10n.rangeInvalid(
          context.numberText(type.min, type.min % 1 == 0 ? 0 : 1),
          context.numberText(type.max, 0),
        );
}

class _EntryForm extends ConsumerStatefulWidget {
  const _EntryForm({required this.member, required this.readings});

  final Member member;
  final List<Reading> readings;

  @override
  ConsumerState<_EntryForm> createState() => _EntryFormState();
}

class _EntryFormState extends ConsumerState<_EntryForm> {
  final _form = GlobalKey<FormState>();
  final _fields = {
    for (final t in MeasurementType.values) t: TextEditingController(),
  };

  /// Null means the moment of saving.
  DateTime? _moment;

  @override
  void dispose() {
    for (final c in _fields.values) {
      c.dispose();
    }
    super.dispose();
  }

  Future<void> _save() async {
    if (!_form.currentState!.validate()) return;
    final values = {
      for (final type in widget.member.tracked)
        if (_fields[type]!.text.trim().isNotEmpty)
          type: parseNumber(_fields[type]!.text)!,
    };
    if (values.isEmpty) {
      showMessage(context, context.l10n.enterSomething);
      return;
    }
    final repo = ref.read(repositoryProvider);
    await repo.saveMeasurements(
      widget.member.id,
      values,
      _moment ?? repo.clock(),
    );
    if (!mounted) return;
    for (final c in _fields.values) {
      c.clear();
    }
    setState(() => _moment = null);
    FocusScope.of(context).unfocus();
    showMessage(context, context.l10n.saved);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final now = ref.watch(nowProvider);
    return Form(
      key: _form,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: 12,
        children: [
          for (final type in MeasurementType.values)
            if (widget.member.tracked.contains(type))
              TextFormField(
                key: ValueKey(type),
                controller: _fields[type],
                keyboardType: const TextInputType.numberWithOptions(
                  decimal: true,
                ),
                textInputAction: TextInputAction.next,
                decoration: InputDecoration(
                  labelText: context.measurementName(type),
                  suffixText: type.unit,
                  helperText: switch (latestReading(widget.readings, type)) {
                    null => null,
                    final last => l10n.lastValue(
                      context.measurementText(type, last.value),
                      context.dateText(Day.of(last.at)),
                    ),
                  },
                ),
                validator: (text) => (text ?? '').trim().isEmpty
                    ? null
                    : _validate(context, type, text),
              ),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              TextButton.icon(
                icon: const Icon(Icons.event),
                label: Text(
                  _moment == null ? l10n.today : context.momentText(_moment!),
                ),
                onPressed: () async {
                  final picked = await pickMoment(context, _moment ?? now, now);
                  if (picked != null && mounted) {
                    setState(() => _moment = picked);
                  }
                },
              ),
              FilledButton(onPressed: _save, child: Text(l10n.save)),
            ],
          ),
        ],
      ),
    );
  }
}

/// A date, then a time, never later than [now].
Future<DateTime?> pickMoment(
  BuildContext context,
  DateTime initial,
  DateTime now,
) async {
  final date = await showDatePicker(
    context: context,
    initialDate: initial,
    firstDate: DateTime(1900),
    lastDate: now,
  );
  if (date == null || !context.mounted) return null;
  final minutes = await pickMinutes(
    context,
    initial.hour * 60 + initial.minute,
  );
  if (minutes == null) return null;
  final moment = Day.of(date).at(minutes);
  return moment.isAfter(now) ? now : moment;
}

class _EditDialog extends ConsumerStatefulWidget {
  const _EditDialog(this.measurement);

  final Measurement measurement;

  @override
  ConsumerState<_EditDialog> createState() => _EditDialogState();
}

class _EditDialogState extends ConsumerState<_EditDialog> {
  final _form = GlobalKey<FormState>();
  TextEditingController? _value;
  late DateTime _moment = widget.measurement.moment;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _value ??= TextEditingController(
      text: '${widget.measurement.value}'.replaceFirst(
        '.',
        context.decimalSeparator,
      ),
    );
  }

  @override
  void dispose() {
    _value?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final m = widget.measurement;
    return AlertDialog(
      title: Text(context.measurementName(m.type)),
      content: Form(
        key: _form,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          spacing: 12,
          children: [
            TextFormField(
              controller: _value,
              autofocus: true,
              keyboardType: const TextInputType.numberWithOptions(
                decimal: true,
              ),
              decoration: InputDecoration(suffixText: m.type.unit),
              validator: (text) => _validate(context, m.type, text),
            ),
            TextButton.icon(
              icon: const Icon(Icons.event),
              label: Text(context.momentText(_moment)),
              onPressed: () async {
                final picked = await pickMoment(
                  context,
                  _moment,
                  ref.read(nowProvider),
                );
                if (picked != null && mounted) setState(() => _moment = picked);
              },
            ),
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: Text(l10n.cancel),
        ),
        FilledButton(
          onPressed: () async {
            if (!_form.currentState!.validate()) return;
            final navigator = Navigator.of(context);
            await ref
                .read(repositoryProvider)
                .saveMeasurement(
                  id: m.id,
                  memberId: m.memberId,
                  type: m.type,
                  value: parseNumber(_value!.text)!,
                  moment: _moment,
                );
            navigator.pop();
          },
          child: Text(l10n.save),
        ),
      ],
    );
  }
}

class _TrackedDialog extends ConsumerStatefulWidget {
  const _TrackedDialog(this.member);

  final Member member;

  @override
  ConsumerState<_TrackedDialog> createState() => _TrackedDialogState();
}

class _TrackedDialogState extends ConsumerState<_TrackedDialog> {
  late final Set<MeasurementType> _tracked = {...widget.member.tracked};

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final m = widget.member;
    return AlertDialog(
      title: Text(l10n.chooseMeasurements),
      contentPadding: const EdgeInsets.symmetric(vertical: 16),
      content: SizedBox(
        width: 400,
        child: ListView(
          shrinkWrap: true,
          children: [
            for (final type in MeasurementType.values)
              CheckboxListTile(
                title: Text(context.measurementName(type)),
                value: _tracked.contains(type),
                onChanged: (on) => setState(
                  () => on! ? _tracked.add(type) : _tracked.remove(type),
                ),
              ),
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: Text(l10n.cancel),
        ),
        FilledButton(
          onPressed: () async {
            final navigator = Navigator.of(context);
            await ref
                .read(repositoryProvider)
                .saveMember(
                  id: m.id,
                  name: m.name,
                  birthDate: m.birthDate,
                  sex: m.sex,
                  color: m.color,
                  tracked: _tracked,
                );
            navigator.pop();
          },
          child: Text(l10n.save),
        ),
      ],
    );
  }
}
