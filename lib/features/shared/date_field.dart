import 'package:material_ui/material_ui.dart';

import '../../domain/day.dart';
import 'format.dart';

class DateField extends StatelessWidget {
  const DateField({
    super.key,
    required this.label,
    required this.value,
    required this.onChanged,
    this.first,
    this.last,
    this.clearable = false,
    this.error,
  });

  final String label;
  final Day? value;
  final ValueChanged<Day?>? onChanged;
  final Day? first;
  final Day? last;
  final bool clearable;
  final String? error;

  @override
  Widget build(BuildContext context) {
    final from = first ?? Day(1900, 1, 1);
    final to = last ?? Day(2100, 12, 31);
    return InkWell(
      borderRadius: BorderRadius.circular(4),
      onTap: onChanged == null
          ? null
          : () async {
              var initial = value ?? Day.of(DateTime.now());
              if (initial < from) initial = from;
              if (initial > to) initial = to;
              final picked = await showDatePicker(
                context: context,
                initialDate: initial.at(0),
                firstDate: from.at(0),
                lastDate: to.at(0),
              );
              if (picked != null) onChanged!(Day.of(picked));
            },
      child: InputDecorator(
        isEmpty: value == null,
        decoration: InputDecoration(
          labelText: label,
          errorText: error,
          enabled: onChanged != null,
          suffixIcon: clearable && value != null
              ? IconButton(
                  tooltip: context.l10n.clear,
                  icon: const Icon(Icons.clear),
                  onPressed: () => onChanged?.call(null),
                )
              : const Icon(Icons.calendar_today),
        ),
        child: value == null ? null : Text(context.dateText(value!)),
      ),
    );
  }
}
