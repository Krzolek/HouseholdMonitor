import 'dart:convert';

import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../domain/name_hints.dart';
import '../../domain/schedule.dart';
import '../shared/format.dart';
import 'bank_screen.dart';

/// Names shipped with the app. Nothing is looked up online.
final nameHintsProvider = FutureProvider.family<List<NameHint>, String>((
  ref,
  language,
) async {
  final data = await rootBundle.load('assets/medicine_names.txt');
  return [
    for (final name in supplementNames[language] ?? const <String>[])
      NameHint(name, MedicineKind.supplement),
    for (final line in const LineSplitter().convert(
      utf8.decode(Uint8List.sublistView(data)),
    ))
      if (line.isNotEmpty && !line.startsWith('#'))
        NameHint(line, MedicineKind.medicine),
  ];
});

/// A name with hints while typing. Any other name can be entered too.
class MedicineNameField extends ConsumerStatefulWidget {
  const MedicineNameField({
    super.key,
    required this.controller,
    required this.autofocus,
    required this.onHint,
  });

  final TextEditingController controller;
  final bool autofocus;
  final ValueChanged<NameHint> onHint;

  @override
  ConsumerState<MedicineNameField> createState() => _MedicineNameFieldState();
}

class _MedicineNameFieldState extends ConsumerState<MedicineNameField> {
  final _focus = FocusNode();
  String? _chosen;

  @override
  void dispose() {
    _focus.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final language = Localizations.localeOf(context).languageCode;
    final hints = ref.watch(nameHintsProvider(language)).value ?? const [];
    return LayoutBuilder(
      builder: (context, constraints) => RawAutocomplete<NameHint>(
        textEditingController: widget.controller,
        focusNode: _focus,
        displayStringForOption: (hint) => hint.name,
        optionsBuilder: (value) =>
            value.text == _chosen ? const [] : matchNames(hints, value.text),
        onSelected: (hint) {
          _chosen = hint.name;
          widget.onHint(hint);
        },
        // Enter keeps what was typed. It must not swap in another medicine.
        fieldViewBuilder: (context, controller, focus, _) => TextFormField(
          controller: controller,
          focusNode: focus,
          autofocus: widget.autofocus,
          textCapitalization: TextCapitalization.sentences,
          decoration: InputDecoration(labelText: context.l10n.medicineName),
          validator: (text) =>
              (text ?? '').trim().isEmpty ? context.l10n.required : null,
        ),
        optionsViewBuilder: (context, onSelected, options) => Align(
          alignment: AlignmentDirectional.topStart,
          child: Material(
            elevation: 4,
            borderRadius: BorderRadius.circular(8),
            clipBehavior: Clip.antiAlias,
            child: ConstrainedBox(
              constraints: BoxConstraints(
                maxHeight: 260,
                maxWidth: constraints.maxWidth,
              ),
              child: ListView(
                padding: EdgeInsets.zero,
                shrinkWrap: true,
                children: [
                  for (final hint in options)
                    ListTile(
                      dense: true,
                      leading: MedicineIcon(hint.kind),
                      title: Text(hint.name),
                      onTap: () => onSelected(hint),
                    ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
