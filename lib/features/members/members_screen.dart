import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../providers.dart';
import '../medicines/plan_editor.dart';
import '../report/report_screen.dart';
import '../shared/format.dart';
import '../shared/widgets.dart';
import 'member_editor.dart';

class MembersScreen extends ConsumerWidget {
  const MembersScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final members = ref.watch(membersProvider).value ?? const [];
    void add() => openPage(context, const MemberEditor());
    return Scaffold(
      appBar: AppBar(title: Text(l10n.people)),
      floatingActionButton: members.isEmpty
          ? null
          : FloatingActionButton.extended(
              onPressed: add,
              icon: const Icon(Icons.add),
              label: Text(l10n.addPerson),
            ),
      body: PageBody(
        children: [
          if (members.isEmpty)
            EmptyHint(
              text: l10n.noPeople,
              action: l10n.addPerson,
              onAction: add,
            ),
          for (final m in members)
            ListTile(
              leading: MemberAvatar(m),
              title: Text(m.name),
              trailing: const Icon(Icons.chevron_right),
              onTap: () => openPage(context, MemberScreen(m.id)),
            ),
        ],
      ),
    );
  }
}

/// One person's plans.
class MemberScreen extends ConsumerWidget {
  const MemberScreen(this.id, {super.key});

  final String id;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final member = ref
        .watch(membersProvider)
        .value
        ?.where((m) => m.id == id)
        .firstOrNull;
    if (member == null) return Scaffold(appBar: AppBar());
    final names = ref.watch(medicineNamesProvider).value ?? const {};
    final plans = [
      for (final p in ref.watch(plansProvider).value ?? const [])
        if (p.memberId == id) p,
    ];
    void add() => openPage(context, PlanEditor(memberId: id));
    return Scaffold(
      appBar: AppBar(
        title: Text(member.name),
        actions: [
          IconButton(
            tooltip: l10n.report,
            icon: const Icon(Icons.picture_as_pdf_outlined),
            onPressed: () => openPage(context, ReportScreen(member)),
          ),
          IconButton(
            tooltip: l10n.editPerson,
            icon: const Icon(Icons.edit_outlined),
            onPressed: () => openPage(context, MemberEditor(member: member)),
          ),
          IconButton(
            tooltip: l10n.delete,
            icon: const Icon(Icons.delete_outline),
            onPressed: () async {
              final navigator = Navigator.of(context);
              if (await confirm(
                context,
                title: l10n.deletePerson(member.name),
                body: l10n.deletePersonBody,
              )) {
                await ref.read(repositoryProvider).deleteMember(id);
                navigator.pop();
              }
            },
          ),
        ],
      ),
      floatingActionButton: plans.isEmpty
          ? null
          : FloatingActionButton.extended(
              onPressed: add,
              icon: const Icon(Icons.add),
              label: Text(l10n.addPlan),
            ),
      body: PageBody(
        children: [
          SectionTitle(l10n.plans),
          if (plans.isEmpty)
            EmptyHint(
              text: l10n.nothingPlanned,
              action: l10n.addPlan,
              onAction: add,
            ),
          for (final plan in plans)
            Card(
              child: ListTile(
                title: Text(names[plan.medicineId]?.name ?? ''),
                subtitle: Text(context.planText(plan)),
                trailing: const Icon(Icons.edit_outlined),
                onTap: () =>
                    openPage(context, PlanEditor(memberId: id, plan: plan)),
              ),
            ),
        ],
      ),
    );
  }
}
