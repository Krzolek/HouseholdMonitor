import 'package:material_ui/material_ui.dart';

import '../../data/database.dart';
import 'format.dart';

const memberColors = [
  Color(0xFF00696D),
  Color(0xFF8B4A62),
  Color(0xFF3F5F90),
  Color(0xFF6B5F10),
  Color(0xFF7D4E7D),
  Color(0xFF3B6939),
  Color(0xFF904B40),
  Color(0xFF5B5D72),
];

class MemberAvatar extends StatelessWidget {
  const MemberAvatar(this.member, {super.key});

  final Member member;

  @override
  Widget build(BuildContext context) => ExcludeSemantics(
    child: CircleAvatar(
      backgroundColor: memberColors[member.color % memberColors.length],
      foregroundColor: Colors.white,
      child: Text(member.name.characters.first.toUpperCase()),
    ),
  );
}

/// Keeps lines readable on a wide PC window.
class PageBody extends StatelessWidget {
  const PageBody({super.key, required this.children, this.form = false});

  final List<Widget> children;

  /// Builds everything at once. A form checks only fields that are built.
  final bool form;

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, constraints) {
      final side = ((constraints.maxWidth - 720) / 2).clamp(
        12.0,
        double.infinity,
      );
      final padding = EdgeInsets.fromLTRB(side, 8, side, 96);
      if (!form) return ListView(padding: padding, children: children);
      return SingleChildScrollView(
        padding: padding,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: children,
        ),
      );
    },
  );
}

/// An error that does not belong to a single field.
class ErrorLine extends StatelessWidget {
  const ErrorLine(this.text, {super.key});

  final String text;

  @override
  Widget build(BuildContext context) =>
      Text(text, style: TextStyle(color: Theme.of(context).colorScheme.error));
}

/// Scrolls to the first error in [form], which may be out of sight.
void showFirstError(GlobalKey<FormState> form) {
  WidgetsBinding.instance.addPostFrameCallback((_) {
    Element? first;
    void visit(Element element) {
      if (first != null) return;
      final widget = element.widget;
      if (widget is ErrorLine ||
          (widget is InputDecorator && widget.decoration.errorText != null)) {
        first = element;
      } else {
        element.visitChildren(visit);
      }
    }

    form.currentContext?.visitChildElements(visit);
    if (first case final found?) {
      Scrollable.ensureVisible(
        found,
        alignment: 0.3,
        duration: const Duration(milliseconds: 250),
      );
    }
  });
}

class EmptyHint extends StatelessWidget {
  const EmptyHint({super.key, required this.text, this.action, this.onAction});

  final String text;
  final String? action;
  final VoidCallback? onAction;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.symmetric(vertical: 40, horizontal: 16),
    child: Column(
      children: [
        Text(text, textAlign: TextAlign.center),
        if (action != null) ...[
          const SizedBox(height: 16),
          FilledButton.icon(
            onPressed: onAction,
            icon: const Icon(Icons.add),
            label: Text(action!),
          ),
        ],
      ],
    ),
  );
}

class SectionTitle extends StatelessWidget {
  const SectionTitle(this.text, {super.key});

  final String text;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.fromLTRB(4, 20, 4, 8),
    child: Semantics(
      // Its own item for screen readers, not joined with what follows.
      container: true,
      header: true,
      child: Text(text, style: Theme.of(context).textTheme.titleMedium),
    ),
  );
}

Future<bool> confirm(
  BuildContext context, {
  required String title,
  String? body,
  String? action,
}) async =>
    await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(title),
        content: body == null ? null : Text(body),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: Text(context.l10n.cancel),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, true),
            child: Text(action ?? context.l10n.delete),
          ),
        ],
      ),
    ) ??
    false;

void showMessage(BuildContext context, String text, {VoidCallback? undo}) =>
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text(text),
          persist: false,
          action: undo == null
              ? null
              : SnackBarAction(label: context.l10n.undo, onPressed: undo),
        ),
      );

Future<T?> openPage<T>(BuildContext context, Widget page) =>
    Navigator.of(context).push<T>(MaterialPageRoute(builder: (_) => page));

Future<int?> pickMinutes(BuildContext context, int initial) async {
  final time = await showTimePicker(
    context: context,
    initialTime: TimeOfDay(hour: initial ~/ 60, minute: initial % 60),
  );
  return time == null ? null : time.hour * 60 + time.minute;
}
