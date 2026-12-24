import 'package:drift/drift.dart' show Value;
import 'package:material_ui/material_ui.dart';

import '../../data/repository.dart';
import '../../domain/day.dart';
import '../../domain/schedule.dart';
import '../../domain/stock.dart';
import '../shared/date_field.dart';
import '../shared/format.dart';
import '../today/dose_sheet.dart';
import 'supply.dart';

/// Changes to a medicine's packages that are not saved yet.
class PackageChanges {
  PackageChanges(this.saved);

  /// Those in the bank, without empty ones.
  final List<Box> saved;
  final List<PackageCount> added = [];
  final Map<String, PackageEdit> edited = {};
  final Set<String> removed = {};

  Future<void> save(Repository repo, String medicineId) => repo.changePackages(
    medicineId,
    add: added,
    edit: edited,
    remove: removed,
  );
}

class PackagesEditor extends StatelessWidget {
  const PackagesEditor({
    super.key,
    required this.changes,
    required this.defaultUnit,
    required this.today,
    required this.onChanged,
  });

  /// Null while loading.
  final PackageChanges? changes;
  final DoseUnit defaultUnit;
  final Day today;
  final VoidCallback onChanged;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final changes = this.changes;
    if (changes == null) return const LinearProgressIndicator();
    final shown = <(PackageCount, void Function(PackageCount), VoidCallback)>[
      for (final box in changes.saved)
        if (!changes.removed.contains(box.id))
          (
            switch (changes.edited[box.id]) {
              null => (
                amount: box.amount,
                unit: box.unit,
                expires: box.expires,
              ),
              final e => (
                amount: e.amount.present ? e.amount.value : box.amount,
                unit: e.unit,
                expires: e.expires,
              ),
            },
            (p) => changes.edited[box.id] = (
              amount: p.amount == box.amount && p.unit == box.unit
                  ? const Value.absent()
                  : Value(p.amount),
              unit: p.unit,
              expires: p.expires,
            ),
            () {
              changes.edited.remove(box.id);
              changes.removed.add(box.id);
            },
          ),
      for (final (i, added) in changes.added.indexed)
        (added, (p) => changes.added[i] = p, () => changes.added.removeAt(i)),
    ];
    Future<PackageCount?> ask([PackageCount? package]) =>
        showDialog<PackageCount>(
          context: context,
          builder: (_) => _PackageDialog(
            package: package,
            unit: package?.unit ?? shown.firstOrNull?.$1.unit ?? defaultUnit,
            // One medicine is counted in one unit.
            fixedUnit: shown.length > (package == null ? 0 : 1),
          ),
        );
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(l10n.stockHelp),
        const SizedBox(height: 8),
        for (final (package, replace, remove) in shown)
          Card.outlined(
            margin: const EdgeInsets.symmetric(vertical: 4),
            child: ListTile(
              leading: const Icon(Icons.inventory_2_outlined),
              title: Text(switch (package.amount) {
                null => l10n.notCounted,
                final amount => context.stockText((
                  amount: amount,
                  unit: package.unit,
                )),
              }),
              subtitle: switch (package.expires) {
                null => null,
                final date => Text(
                  context.expiryText(date, today),
                  style: date < today
                      ? TextStyle(color: Theme.of(context).colorScheme.error)
                      : null,
                ),
              },
              onTap: () async {
                final edited = await ask(package);
                if (edited == null) return;
                replace(edited);
                onChanged();
              },
              trailing: IconButton(
                tooltip: l10n.delete,
                icon: const Icon(Icons.delete_outline),
                onPressed: () {
                  remove();
                  onChanged();
                },
              ),
            ),
          ),
        TextButton.icon(
          onPressed: () async {
            final added = await ask();
            if (added == null) return;
            changes.added.add(added);
            onChanged();
          },
          icon: const Icon(Icons.add),
          label: Text(l10n.addPackage),
        ),
      ],
    );
  }
}

class _PackageDialog extends StatefulWidget {
  const _PackageDialog({
    this.package,
    required this.unit,
    required this.fixedUnit,
  });

  final PackageCount? package;
  final DoseUnit unit;
  final bool fixedUnit;

  @override
  State<_PackageDialog> createState() => _PackageDialogState();
}

class _PackageDialogState extends State<_PackageDialog> {
  final _form = GlobalKey<FormState>();
  final _amount = TextEditingController();
  late DoseUnit _unit = widget.unit;
  late Day? _expires = widget.package?.expires;

  /// The amount as first shown, which may be rounded.
  String? _shown;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_shown != null) return;
    final amount = widget.package?.amount;
    _shown = amount == null ? '' : context.stockNumber(amount);
    _amount.text = _shown!;
  }

  @override
  void dispose() {
    _amount.dispose();
    super.dispose();
  }

  String? _check(String? text) {
    if ((text ?? '').trim().isEmpty) {
      return _expires == null ? context.l10n.packageNeeds : null;
    }
    return parseStock(text!) == null ? context.l10n.amountInvalid : null;
  }

  void _done() {
    if (!_form.currentState!.validate()) return;
    Navigator.pop<PackageCount>(context, (
      amount: _amount.text == _shown
          ? widget.package?.amount
          : parseStock(_amount.text),
      unit: _unit,
      expires: _expires,
    ));
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final isNew = widget.package == null;
    return AlertDialog(
      title: Text(isNew ? l10n.addPackage : l10n.editPackage),
      scrollable: true,
      content: Form(
        key: _form,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          spacing: 16,
          children: [
            TextFormField(
              controller: _amount,
              autofocus: isNew,
              decoration: InputDecoration(
                labelText: isNew ? l10n.packageAmount : l10n.packageLeft,
                suffixText: widget.fixedUnit
                    ? context.unitTextFor(_unit, 5)
                    : null,
                errorMaxLines: 3,
              ),
              validator: _check,
              onFieldSubmitted: (_) => _done(),
            ),
            if (!widget.fixedUnit)
              UnitField(
                unit: _unit,
                onUnit: (unit) => setState(() => _unit = unit),
              ),
            DateField(
              label: l10n.expiryDate,
              value: _expires,
              clearable: true,
              onChanged: (day) => setState(() => _expires = day),
            ),
            Text(l10n.expiryHelp, style: Theme.of(context).textTheme.bodySmall),
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: Text(l10n.cancel),
        ),
        FilledButton(onPressed: _done, child: Text(isNew ? l10n.add : l10n.ok)),
      ],
    );
  }
}
