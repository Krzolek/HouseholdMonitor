import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../data/database.dart';
import '../../domain/body.dart';
import '../../domain/day.dart';
import '../../providers.dart';
import 'format.dart';

/// Names from earlier doses, such as a grandparent who is not in the app.
final giverNamesProvider = FutureProvider.autoDispose<List<String>>(
  (ref) => ref.watch(repositoryProvider).giverNames(),
);

/// Everyone who may give medicines. Someone without a birth date is offered
/// too, because they may be an adult.
List<String> possibleGivers(
  List<Member> members,
  List<String> earlier,
  String current,
  Day today,
) {
  final children = {
    for (final m in members)
      if (m.birthDate != null && ageOn(today, m.birthDate!) < 18) m.name,
  };
  final adults = {
    for (final m in members)
      if (!children.contains(m.name)) m.name,
  };
  final others = {
    for (final name in earlier)
      if (!children.contains(name)) name,
    if (current.isNotEmpty) current,
  }.difference(adults).toList()..sort();
  return [...adults, ...others];
}

/// Chooses who gives a dose, or adds a name that is not in the household.
class GiverField extends ConsumerStatefulWidget {
  const GiverField({
    super.key,
    required this.label,
    required this.value,
    required this.onChanged,
    this.help,
  });

  final String label;
  final String? help;

  /// Empty when not set.
  final String value;
  final ValueChanged<String> onChanged;

  @override
  ConsumerState<GiverField> createState() => _GiverFieldState();
}

class _GiverFieldState extends ConsumerState<GiverField> {
  int _cancelled = 0;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final names = possibleGivers(
      ref.watch(membersProvider).value ?? const [],
      ref.watch(giverNamesProvider).value ?? const [],
      widget.value,
      ref.watch(todayProvider),
    );
    return DropdownButtonFormField<String?>(
      // Shows the old choice again when adding a name is cancelled.
      key: ValueKey((widget.value, _cancelled)),
      initialValue: widget.value,
      isExpanded: true,
      decoration: InputDecoration(
        labelText: widget.label,
        helperText: widget.help,
        helperMaxLines: 2,
      ),
      items: [
        DropdownMenuItem(value: '', child: Text(l10n.notSet)),
        for (final name in names)
          DropdownMenuItem(
            value: name,
            child: Text(name, overflow: TextOverflow.ellipsis),
          ),
        DropdownMenuItem(
          value: null,
          child: Text(l10n.someoneElse, overflow: TextOverflow.ellipsis),
        ),
      ],
      onChanged: (name) async {
        final chosen =
            name ??
            await showDialog<String>(
              context: context,
              builder: (_) => const _NameDialog(),
            );
        if (!mounted) return;
        if (chosen == null) {
          setState(() => _cancelled++);
        } else {
          widget.onChanged(chosen);
        }
      },
    );
  }
}

class _NameDialog extends StatefulWidget {
  const _NameDialog();

  @override
  State<_NameDialog> createState() => _NameDialogState();
}

class _NameDialogState extends State<_NameDialog> {
  final _name = TextEditingController();

  @override
  void dispose() {
    _name.dispose();
    super.dispose();
  }

  void _done() {
    final name = _name.text.trim();
    if (name.isNotEmpty) Navigator.pop(context, name);
  }

  @override
  Widget build(BuildContext context) => AlertDialog(
    title: Text(context.l10n.someoneElse),
    content: TextField(
      controller: _name,
      autofocus: true,
      textCapitalization: TextCapitalization.words,
      decoration: InputDecoration(
        labelText: context.l10n.name,
        hintText: context.l10n.someoneElseHint,
      ),
      onSubmitted: (_) => _done(),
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
