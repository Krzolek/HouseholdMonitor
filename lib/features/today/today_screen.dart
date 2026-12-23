import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../data/database.dart';
import '../../data/settings.dart';
import '../../domain/day.dart';
import '../../providers.dart';
import '../measurements/measurements_screen.dart';
import '../medicines/bank_screen.dart';
import '../medicines/supply_notice.dart';
import '../members/member_editor.dart';
import '../members/members_screen.dart';
import '../settings/settings_screen.dart';
import '../shared/format.dart';
import '../shared/widgets.dart';
import 'day_view.dart';
import 'member_card.dart';

/// The first screen: what everyone takes today.
class TodayScreen extends ConsumerStatefulWidget {
  const TodayScreen({super.key});

  @override
  ConsumerState<TodayScreen> createState() => _TodayScreenState();
}

class _TodayScreenState extends ConsumerState<TodayScreen> {
  /// Null follows the current day.
  Day? _chosen;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final today = ref.watch(todayProvider);
    final day = _chosen ?? today;
    final settings = ref.watch(settingsProvider);
    final change = ref.read(settingsProvider.notifier).change;
    final members = ref.watch(membersProvider).value;
    final plans = ref.watch(plansProvider).value;
    final logs = ref.watch(logsProvider(day)).value;

    void go(Day target) =>
        setState(() => _chosen = target == today ? null : target);

    final Widget body;
    if (members == null || plans == null || logs == null) {
      body = const Center(child: CircularProgressIndicator());
    } else if (members.isEmpty) {
      body = PageBody(
        children: [
          EmptyHint(
            text: l10n.noPeople,
            action: l10n.addPerson,
            onAction: () => openPage(context, const MemberEditor()),
          ),
        ],
      );
    } else {
      final onePerson = settings.layout == TodayLayout.onePerson;
      final selected = members.firstWhere(
        (m) => m.id == settings.memberId,
        orElse: () => members.first,
      );
      body = PageBody(
        children: [
          _DayBar(day: day, today: today, onDay: go),
          const SizedBox(height: 4),
          if (day == today) const SupplyNotice(),
          SegmentedButton<TodayLayout>(
            showSelectedIcon: false,
            segments: [
              ButtonSegment(
                value: TodayLayout.everyone,
                icon: const Icon(Icons.groups_outlined),
                label: Text(l10n.layoutEveryone),
              ),
              ButtonSegment(
                value: TodayLayout.onePerson,
                icon: const Icon(Icons.person_outline),
                label: Text(l10n.layoutOnePerson),
              ),
            ],
            selected: {settings.layout},
            onSelectionChanged: (s) =>
                change((v) => v.copyWith(layout: s.single)),
          ),
          if (onePerson)
            MemberChips(
              members: members,
              selected: selected.id,
              onSelected: (id) => change((v) => v.copyWith(memberId: () => id)),
            ),
          const SizedBox(height: 8),
          for (final member in onePerson ? [selected] : members)
            MemberCard(
              key: ValueKey(member.id),
              member: member,
              day: day,
              view: DayView.build(day, member.id, plans, logs),
            ),
        ],
      );
    }
    final pages = <(IconData, String, Widget)>[
      (
        Icons.monitor_weight_outlined,
        l10n.measurements,
        const MeasurementsScreen(),
      ),
      (Icons.groups_outlined, l10n.people, const MembersScreen()),
      (Icons.medication_outlined, l10n.medicineBank, const BankScreen()),
      (Icons.settings_outlined, l10n.settings, const SettingsScreen()),
    ];
    return Scaffold(
      appBar: AppBar(
        title: MediaQuery.sizeOf(context).width < 380
            ? null
            : FittedBox(fit: BoxFit.scaleDown, child: Text(l10n.appTitle)),
        actions: [
          for (final (icon, text, page) in pages)
            IconButton(
              tooltip: text,
              icon: Icon(icon),
              onPressed: () => openPage(context, page),
            ),
          // The same pages again, with their names.
          PopupMenuButton<Widget>(
            tooltip: l10n.more,
            onSelected: (page) => openPage(context, page),
            itemBuilder: (context) => [
              for (final (icon, text, page) in pages)
                PopupMenuItem(
                  value: page,
                  child: ListTile(
                    contentPadding: EdgeInsets.zero,
                    leading: Icon(icon),
                    title: Text(text),
                  ),
                ),
            ],
          ),
        ],
      ),
      body: body,
    );
  }
}

class _DayBar extends StatelessWidget {
  const _DayBar({required this.day, required this.today, required this.onDay});

  final Day day;
  final Day today;
  final ValueChanged<Day> onDay;

  @override
  Widget build(BuildContext context) => Row(
    children: [
      IconButton(
        tooltip: context.l10n.previousDay,
        icon: const Icon(Icons.chevron_left),
        onPressed: () => onDay(day.addDays(-1)),
      ),
      Expanded(
        child: TextButton(
          onPressed: () async {
            final picked = await showDatePicker(
              context: context,
              initialDate: day.at(0),
              firstDate: DateTime(2000),
              lastDate: today.addDays(366).at(0),
            );
            if (picked != null) onDay(Day.of(picked));
          },
          child: Text(
            day == today
                ? '${context.l10n.today}, ${context.dateText(day)}'
                : context.dayTitle(day, today),
            style: Theme.of(context).textTheme.titleMedium,
          ),
        ),
      ),
      if (day != today)
        IconButton(
          tooltip: context.l10n.backToToday,
          icon: const Icon(Icons.today),
          onPressed: () => onDay(today),
        ),
      IconButton(
        tooltip: context.l10n.nextDay,
        icon: const Icon(Icons.chevron_right),
        onPressed: () => onDay(day.addDays(1)),
      ),
    ],
  );
}

class MemberChips extends StatelessWidget {
  const MemberChips({
    super.key,
    required this.members,
    required this.selected,
    required this.onSelected,
  });

  final List<Member> members;
  final String selected;
  final ValueChanged<String> onSelected;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(top: 8),
    child: Wrap(
      spacing: 8,
      runSpacing: 4,
      children: [
        for (final m in members)
          ChoiceChip(
            label: Text(m.name),
            selected: m.id == selected,
            onSelected: (_) => onSelected(m.id),
          ),
      ],
    ),
  );
}
