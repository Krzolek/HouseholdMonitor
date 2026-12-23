import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../data/database.dart';
import '../../domain/day.dart';
import '../../domain/on_demand.dart';
import '../../domain/schedule.dart';
import '../../providers.dart';
import '../medicines/plan_editor.dart';
import '../members/members_screen.dart';
import '../shared/format.dart';
import '../shared/widgets.dart';
import 'day_view.dart';
import 'dose_sheet.dart';

class MemberCard extends ConsumerWidget {
  const MemberCard({
    super.key,
    required this.member,
    required this.day,
    required this.view,
  });

  final Member member;
  final Day day;
  final DayView view;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final hideDone = ref.watch(settingsProvider).hideDone;
    final canRecord = day <= ref.watch(todayProvider);
    final total = view.due.length;
    return Card(
      margin: const EdgeInsets.symmetric(vertical: 6),
      clipBehavior: Clip.antiAlias,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          ListTile(
            onTap: () => openPage(context, MemberScreen(member.id)),
            leading: MemberAvatar(member),
            title: Text(
              member.name,
              style: Theme.of(context).textTheme.titleLarge,
            ),
            trailing: total == 0
                ? null
                : view.done == total
                ? Text(l10n.allDone)
                : Text(l10n.progress(view.done, total)),
          ),
          if (view.isEmpty)
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 0, 16, 12),
              child: Row(
                children: [
                  Expanded(child: Text(l10n.nothingPlanned)),
                  TextButton.icon(
                    onPressed: () =>
                        openPage(context, PlanEditor(memberId: member.id)),
                    icon: const Icon(Icons.add),
                    label: Text(l10n.addPlan),
                  ),
                ],
              ),
            ),
          for (final part in DayPart.values)
            ..._part(context, ref, part, hideDone, canRecord),
          if (view.onDemand.isNotEmpty) _GroupTitle(l10n.onDemand),
          for (final item in view.onDemand)
            _OnDemandRow(item: item, day: day, canRecord: canRecord),
          if (view.other.isNotEmpty) _GroupTitle(l10n.otherRecords),
          for (final log in view.other) _OtherRow(log),
          const SizedBox(height: 4),
        ],
      ),
    );
  }

  List<Widget> _part(
    BuildContext context,
    WidgetRef ref,
    DayPart part,
    bool hideDone,
    bool canRecord,
  ) {
    final l10n = context.l10n;
    final doses = [
      for (final d in view.due)
        if (DayPart.of(d.slot.minutes) == part &&
            !(hideDone && !d.pending && !d.recordedTwice))
          d,
    ];
    if (doses.isEmpty) return const [];
    final pending = view.pendingIn(part);
    return [
      _GroupTitle(
        switch (part) {
          DayPart.morning => l10n.morning,
          DayPart.midday => l10n.midday,
          DayPart.evening => l10n.evening,
        },
        action: canRecord && pending.length > 1
            ? IconButton(
                tooltip: switch (part) {
                  DayPart.morning => l10n.takeAllMorning,
                  DayPart.midday => l10n.takeAllMidday,
                  DayPart.evening => l10n.takeAllEvening,
                },
                icon: const Icon(Icons.done_all),
                onPressed: () => recordScheduled(context, ref, day, pending),
              )
            : null,
      ),
      for (final dose in doses)
        _DueRow(dose: dose, day: day, canRecord: canRecord),
    ];
  }
}

/// Records doses as planned, with one undo for all of them.
Future<void> recordScheduled(
  BuildContext context,
  WidgetRef ref,
  Day day,
  List<DueDose> doses, {
  DoseStatus status = DoseStatus.taken,
}) async {
  final repo = ref.read(repositoryProvider);
  final names = ref.read(medicineNamesProvider).value ?? const {};
  final giver = ref.read(settingsProvider).giverName;
  final now = repo.clock();
  final ids = await repo.db.transaction(
    () async => [
      for (final d in doses)
        await repo.recordDose(
          plan: d.plan,
          slotId: d.slot.id,
          day: day,
          status: status,
          amount: d.slot.amount,
          unit: d.revision.unit,
          moment: day == Day.of(now) ? now : day.at(d.slot.minutes),
          givenBy: giver,
        ),
    ],
  );
  if (!context.mounted) return;
  showMessage(
    context,
    ids.length == 1
        ? context.l10n.recorded(names[doses.single.plan.medicineId]?.name ?? '')
        : context.l10n.recordedMany(ids.length),
    undo: () async {
      for (final id in ids) {
        await repo.deleteDose(id);
      }
    },
  );
}

class _GroupTitle extends StatelessWidget {
  const _GroupTitle(this.text, {this.action});

  final String text;
  final Widget? action;

  @override
  Widget build(BuildContext context) => ConstrainedBox(
    constraints: const BoxConstraints(minHeight: 40),
    child: Padding(
      padding: const EdgeInsets.only(left: 16, right: 8),
      child: Row(
        children: [
          Expanded(
            child: Semantics(
              header: true,
              child: Text(
                text,
                style: Theme.of(context).textTheme.labelLarge
                    ?.copyWith(color: Theme.of(context).colorScheme.primary),
              ),
            ),
          ),
          ?action,
        ],
      ),
    ),
  );
}

enum _DoseAction { skip, change, undo }

class _DueRow extends ConsumerWidget {
  const _DueRow({
    required this.dose,
    required this.day,
    required this.canRecord,
  });

  final DueDose dose;
  final Day day;
  final bool canRecord;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final colors = Theme.of(context).colorScheme;
    final name =
        ref.watch(medicineNamesProvider).value?[dose.plan.medicineId]?.name ??
        '';
    final log = dose.log;
    final repo = ref.read(repositoryProvider);
    final planned = day.at(dose.slot.minutes);
    final overdue =
        log == null &&
        ref.watch(nowProvider).difference(planned) >
            const Duration(minutes: 30);

    Future<void> undo() async {
      if (log != null) await repo.deleteDose(log.id);
    }

    void change() => DoseSheet.show(
      context,
      DoseSheet(
        plan: dose.plan,
        revision: dose.revision,
        day: day,
        title: name,
        slot: dose.slot,
        log: log,
      ),
    );

    final amount = context.doseText(
      log?.amount ?? dose.slot.amount,
      log?.unit ?? dose.revision.unit,
    );
    final details = [
      context.minutesText(dose.slot.minutes),
      amount,
      if (dose.revision.instructions.isNotEmpty) dose.revision.instructions,
    ].join(' · ');
    final state = switch (log?.status) {
      null => overdue ? l10n.overdue : null,
      DoseStatus.skipped => l10n.skipped,
      DoseStatus.taken => [
        l10n.takenAt(context.timeText(log!.moment)),
        if (log.givenBy.isNotEmpty) l10n.byPerson(log.givenBy),
      ].join(' '),
    };
    return ListTile(
      contentPadding: const EdgeInsets.only(left: 4, right: 4),
      leading: IconButton(
        tooltip: log == null ? l10n.markTaken(name) : l10n.undoFor(name),
        iconSize: 32,
        color: log == null ? null : colors.primary,
        icon: Icon(switch (log?.status) {
          null => Icons.radio_button_unchecked,
          DoseStatus.taken => Icons.check_circle,
          DoseStatus.skipped => Icons.remove_circle_outline,
        }),
        onPressed: !canRecord
            ? null
            : log == null
            ? () => recordScheduled(context, ref, day, [dose])
            : undo,
      ),
      title: Text(name),
      subtitle: Text.rich(
        TextSpan(
          text: details,
          children: [
            if (state != null)
              TextSpan(
                text: '\n$state',
                style: TextStyle(color: overdue ? colors.error : null),
              ),
            if (log != null && log.note.isNotEmpty)
              TextSpan(text: '\n${log.note}'),
            if (dose.recordedTwice)
              TextSpan(
                text: '\n${l10n.recordedTwice}',
                style: TextStyle(color: colors.error),
              ),
          ],
        ),
      ),
      onTap: canRecord ? change : null,
      trailing: canRecord
          ? PopupMenuButton<_DoseAction>(
              tooltip: l10n.moreFor(name),
              onSelected: (action) => switch (action) {
                _DoseAction.skip => recordScheduled(context, ref, day, [
                  dose,
                ], status: DoseStatus.skipped),
                _DoseAction.change => change(),
                _DoseAction.undo => undo(),
              },
              itemBuilder: (_) => [
                if (log?.status != DoseStatus.skipped)
                  PopupMenuItem(
                    value: _DoseAction.skip,
                    child: Text(l10n.skip),
                  ),
                PopupMenuItem(
                  value: _DoseAction.change,
                  child: Text(l10n.changeDose),
                ),
                if (log != null)
                  PopupMenuItem(
                    value: _DoseAction.undo,
                    child: Text(l10n.undo),
                  ),
              ],
            )
          : null,
    );
  }
}

class _OnDemandRow extends ConsumerWidget {
  const _OnDemandRow({
    required this.item,
    required this.day,
    required this.canRecord,
  });

  final OnDemandPlan item;
  final Day day;
  final bool canRecord;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final plan = item.plan;
    final revision = item.revision;
    final name =
        ref.watch(medicineNamesProvider).value?[plan.medicineId]?.name ?? '';
    final now = ref.watch(nowProvider);
    final today = day == ref.watch(todayProvider);
    final taken = [
      for (final l in ref.watch(takenProvider(day)).value ?? const <DoseLog>[])
        if (l.memberId == plan.memberId && l.medicineId == plan.medicineId) l,
    ];
    final last = taken.firstOrNull;
    final check = OnDemandCheck.at(
      now,
      taken.map((l) => l.moment),
      minGapMinutes: revision.minGapMinutes,
      maxPerDay: revision.maxPerDay,
    );

    void open([DoseLog? log]) => DoseSheet.show(
      context,
      DoseSheet(
        plan: plan,
        revision: revision,
        day: day,
        title: name,
        log: log,
      ),
    );

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        ListTile(
          title: Text(name),
          subtitle: Text(
            [
              [
                context.doseText(revision.onDemandAmount, revision.unit),
                if (revision.instructions.isNotEmpty) revision.instructions,
              ].join(' · '),
              if (today && last == null) l10n.notGivenRecently,
              if (today && last != null)
                [
                  l10n.lastGiven(
                    context.agoText(now.difference(last.moment)),
                    context.timeText(last.moment),
                  ),
                  if (last.givenBy.isNotEmpty) l10n.byPerson(last.givenBy),
                ].join(' '),
            ].join('\n'),
          ),
          trailing: FilledButton.tonal(
            onPressed: canRecord ? open : null,
            child: Text(l10n.give),
          ),
        ),
        if (today && !check.ok)
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 0, 16, 8),
            child: LimitWarning(check),
          ),
        if (item.logs.isNotEmpty)
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 0, 16, 8),
            child: Wrap(
              spacing: 8,
              children: [
                for (final log in item.logs)
                  InputChip(
                    label: Text(
                      '${context.timeText(log.moment)} · '
                      '${context.doseText(log.amount, log.unit)}',
                    ),
                    onPressed: () => open(log),
                    deleteButtonTooltipMessage: l10n.delete,
                    onDeleted: () async {
                      if (await confirm(context, title: l10n.deleteEntry)) {
                        await ref.read(repositoryProvider).deleteDose(log.id);
                      }
                    },
                  ),
              ],
            ),
          ),
      ],
    );
  }
}

class _OtherRow extends ConsumerWidget {
  const _OtherRow(this.log);

  final DoseLog log;

  @override
  Widget build(BuildContext context, WidgetRef ref) => ListTile(
    title: Text(
      ref.watch(medicineNamesProvider).value?[log.medicineId]?.name ?? '',
    ),
    subtitle: Text(
      [
        context.timeText(log.moment),
        context.doseText(log.amount, log.unit),
        log.status == DoseStatus.taken
            ? context.l10n.taken
            : context.l10n.skipped,
      ].join(' · '),
    ),
    trailing: IconButton(
      tooltip: context.l10n.delete,
      icon: const Icon(Icons.delete_outline),
      onPressed: () async {
        if (await confirm(context, title: context.l10n.deleteEntry)) {
          await ref.read(repositoryProvider).deleteDose(log.id);
        }
      },
    ),
  );
}
