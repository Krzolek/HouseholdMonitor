import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../providers.dart';
import '../shared/widgets.dart';
import 'medicine_editor.dart';
import 'supply.dart';

/// Medicines that run out or expire soon. Takes no space when there are none.
class SupplyNotice extends ConsumerWidget {
  const SupplyNotice({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final today = ref.watch(todayProvider);
    final warnDays = ref.watch(settingsProvider).warnDays;
    final colors = Theme.of(context).colorScheme;
    final lines = [
      for (final s in ref.watch(suppliesProvider))
        if ([
              if (s.low(warnDays)) ?context.lowText(s),
              for (final date in s.expiryDates)
                if (s.isSoon(date, warnDays)) context.expiryText(date, today),
            ]
            case final texts when texts.isNotEmpty)
          (s.medicine, texts.join(' · ')),
    ];
    if (lines.isEmpty) return const SizedBox.shrink();
    return Card.filled(
      margin: const EdgeInsets.only(bottom: 8),
      color: colors.tertiaryContainer,
      clipBehavior: Clip.antiAlias,
      child: Column(
        children: [
          for (final (medicine, text) in lines)
            ListTile(
              dense: true,
              textColor: colors.onTertiaryContainer,
              iconColor: colors.onTertiaryContainer,
              leading: const Icon(Icons.inventory_2_outlined),
              title: Text(medicine.name),
              subtitle: Text(text),
              trailing: const Icon(Icons.chevron_right),
              onTap: () =>
                  openPage(context, MedicineEditor(medicine: medicine)),
            ),
        ],
      ),
    );
  }
}
