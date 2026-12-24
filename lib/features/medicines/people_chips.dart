import 'package:material_ui/material_ui.dart';

import '../../data/database.dart';
import '../shared/format.dart';
import '../shared/widgets.dart';

/// Chooses several people who take the same medicine.
class PeopleChips extends StatelessWidget {
  const PeopleChips({
    super.key,
    required this.members,
    required this.selected,
    required this.onChanged,
    this.already = const {},
    this.error,
  });

  final List<Member> members;

  /// Changed in place.
  final Set<String> selected;
  final VoidCallback onChanged;

  /// People who have this medicine in their plan, so nobody gets it twice by
  /// mistake.
  final Set<String> already;
  final String? error;

  @override
  Widget build(BuildContext context) {
    final names = [
      for (final m in members)
        if (already.contains(m.id)) m.name,
    ];
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SectionTitle(context.l10n.whoTakes),
        Wrap(
          spacing: 8,
          runSpacing: 4,
          children: [
            for (final m in members)
              FilterChip(
                label: Text(m.name),
                selected: selected.contains(m.id),
                onSelected: (on) {
                  on ? selected.add(m.id) : selected.remove(m.id);
                  onChanged();
                },
              ),
          ],
        ),
        if (names.isNotEmpty)
          Padding(
            padding: const EdgeInsets.only(top: 4),
            child: Text(context.l10n.alreadyTake(names.join(', '))),
          ),
        if (error != null) ErrorLine(error!),
      ],
    );
  }
}
