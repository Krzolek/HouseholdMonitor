import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../data/database.dart';
import '../../domain/schedule.dart';
import '../../providers.dart';
import '../shared/format.dart';
import '../shared/widgets.dart';
import 'medicine_editor.dart';
import 'plan_editor.dart';
import 'supply.dart';

/// The shared list of medicines and supplements.
class BankScreen extends ConsumerWidget {
  const BankScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final supplies = ref.watch(suppliesProvider);
    final today = ref.watch(todayProvider);
    final warnDays = ref.watch(settingsProvider).warnDays;
    final error = TextStyle(color: Theme.of(context).colorScheme.error);
    final plans = ref.watch(plansProvider).value ?? const [];
    final members = ref.watch(membersProvider).value ?? const [];
    void add() => openPage(context, const MedicineEditor(askWho: true));
    return Scaffold(
      appBar: AppBar(title: Text(l10n.medicineBank)),
      floatingActionButton: supplies.isEmpty
          ? null
          : FloatingActionButton.extended(
              onPressed: add,
              icon: const Icon(Icons.add),
              label: Text(l10n.add),
            ),
      body: PageBody(
        children: [
          if (supplies.isEmpty)
            EmptyHint(text: l10n.bankEmpty, action: l10n.add, onAction: add),
          for (final (s, m) in supplies.map((s) => (s, s.medicine)))
            ListTile(
              leading: MedicineIcon(m.kind),
              title: Text(m.name),
              subtitle: Text.rich(
                TextSpan(
                  text: [
                    context.doseText(m.defaultAmount, m.defaultUnit),
                    if (m.note.isNotEmpty) m.note,
                    for (final person in members)
                      if (plans.any(
                        (p) => p.medicineId == m.id && p.memberId == person.id,
                      ))
                        person.name,
                  ].join(' · '),
                  children: [
                    if (s.left case final left?) ...[
                      TextSpan(
                        text: '\n${l10n.inStock(context.stockText(left))}',
                      ),
                      if (context.lowText(s) case final text?)
                        TextSpan(
                          text: ' · $text',
                          style: s.low(warnDays) ? error : null,
                        ),
                    ],
                    if (s.forecast.uncounted)
                      TextSpan(text: '\n${l10n.stockUncounted}', style: error),
                    for (final date in s.expiryDates)
                      TextSpan(
                        text: '\n${context.expiryText(date, today)}',
                        style: s.isSoon(date, warnDays) ? error : null,
                      ),
                  ],
                ),
              ),
              onTap: () => openPage(context, MedicineEditor(medicine: m)),
              trailing: members.isEmpty
                  ? null
                  : IconButton(
                      tooltip: l10n.linkPeople(m.name),
                      icon: const Icon(Icons.person_add_alt),
                      onPressed: () =>
                          openPage(context, PlanEditor(medicineId: m.id)),
                    ),
            ),
        ],
      ),
    );
  }
}

class MedicineIcon extends StatelessWidget {
  const MedicineIcon(this.kind, {super.key});

  final MedicineKind kind;

  @override
  Widget build(BuildContext context) => Icon(
    kind == MedicineKind.medicine
        ? Icons.medication_outlined
        : Icons.eco_outlined,
    semanticLabel: kind == MedicineKind.medicine
        ? context.l10n.medicine
        : context.l10n.supplement,
  );
}

/// Picks a bank entry or adds a new one. Returns the medicine's id.
class MedicinePicker extends ConsumerWidget {
  const MedicinePicker({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final List<Medicine> medicines =
        ref.watch(medicinesProvider).value ?? const [];
    return Scaffold(
      appBar: AppBar(title: Text(l10n.chooseMedicine)),
      body: PageBody(
        children: [
          ListTile(
            leading: const Icon(Icons.add),
            title: Text(l10n.addMedicine),
            onTap: () async {
              final navigator = Navigator.of(context);
              final id = await openPage<String>(
                context,
                const MedicineEditor(),
              );
              if (id != null) navigator.pop(id);
            },
          ),
          const Divider(),
          for (final m in medicines)
            ListTile(
              leading: MedicineIcon(m.kind),
              title: Text(m.name),
              subtitle: Text(context.doseText(m.defaultAmount, m.defaultUnit)),
              onTap: () => Navigator.pop(context, m.id),
            ),
        ],
      ),
    );
  }
}
