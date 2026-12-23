import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../data/database.dart';
import '../../domain/body.dart';
import '../../domain/day.dart';
import '../../providers.dart';
import '../shared/date_field.dart';
import '../shared/format.dart';
import '../shared/widgets.dart';

class MemberEditor extends ConsumerStatefulWidget {
  const MemberEditor({super.key, this.member});

  final Member? member;

  @override
  ConsumerState<MemberEditor> createState() => _MemberEditorState();
}

class _MemberEditorState extends ConsumerState<MemberEditor> {
  final _form = GlobalKey<FormState>();
  late final _name = TextEditingController(text: widget.member?.name);
  late Day? _birth = widget.member?.birthDate;
  late Sex? _sex = widget.member?.sex;
  late int _color =
      widget.member?.color ??
      (ref.read(membersProvider).value?.length ?? 0) % memberColors.length;

  @override
  void dispose() {
    _name.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    if (!_form.currentState!.validate()) return;
    await ref
        .read(repositoryProvider)
        .saveMember(
          id: widget.member?.id,
          name: _name.text.trim(),
          birthDate: _birth,
          sex: _sex,
          color: _color,
          tracked: widget.member?.tracked ?? MeasurementType.defaults,
        );
    if (mounted) Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return Scaffold(
      appBar: AppBar(
        title: Text(widget.member == null ? l10n.addPerson : l10n.editPerson),
        actions: [TextButton(onPressed: _save, child: Text(l10n.save))],
      ),
      body: Form(
        key: _form,
        child: PageBody(
          form: true,
          children: [
            const SizedBox(height: 8),
            TextFormField(
              controller: _name,
              autofocus: widget.member == null,
              textCapitalization: TextCapitalization.words,
              decoration: InputDecoration(labelText: l10n.name),
              validator: (text) =>
                  (text ?? '').trim().isEmpty ? l10n.required : null,
              onFieldSubmitted: (_) => _save(),
            ),
            const SizedBox(height: 16),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                for (final (i, color) in memberColors.indexed)
                  IconButton.filled(
                    style: IconButton.styleFrom(
                      backgroundColor: color,
                      foregroundColor: Colors.white,
                    ),
                    isSelected: i == _color,
                    icon: Icon(i == _color ? Icons.check : null),
                    onPressed: () => setState(() => _color = i),
                  ),
              ],
            ),
            const SizedBox(height: 16),
            DateField(
              label: l10n.birthDate,
              value: _birth,
              last: ref.watch(todayProvider),
              clearable: true,
              onChanged: (day) => setState(() => _birth = day),
            ),
            const SizedBox(height: 16),
            DropdownButtonFormField<Sex?>(
              initialValue: _sex,
              isExpanded: true,
              decoration: InputDecoration(
                labelText: l10n.sex,
                helperText: l10n.bodyInfoHelp,
                helperMaxLines: 3,
              ),
              items: [
                DropdownMenuItem(child: Text(l10n.notSet)),
                DropdownMenuItem(value: Sex.female, child: Text(l10n.female)),
                DropdownMenuItem(value: Sex.male, child: Text(l10n.male)),
              ],
              onChanged: (sex) => setState(() => _sex = sex),
            ),
          ],
        ),
      ),
    );
  }
}
