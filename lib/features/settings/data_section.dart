import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../data/files.dart';
import '../../data/snapshot.dart';
import '../../data/sync.dart';
import '../../domain/day.dart';
import '../../providers.dart';
import '../reminders/notifier.dart';
import '../shared/format.dart';
import '../shared/widgets.dart';

/// Backup, view profile and folder sync.
class DataSection extends ConsumerWidget {
  const DataSection({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final files = ref.read(fileDialogsProvider);
    final repo = ref.read(repositoryProvider);
    final folder = ref.watch(settingsProvider).syncFolder;
    final change = ref.read(settingsProvider.notifier).change;

    Future<void> guarded(Future<void> Function() action) async {
      try {
        await action();
      } on SnapshotException catch (e) {
        if (!context.mounted) return;
        showMessage(context, switch (e.reason) {
          SnapshotProblem.notASnapshot => l10n.fileNotBackup,
          SnapshotProblem.newerVersion => l10n.fileNewer,
        });
      } on FormatException {
        if (context.mounted) showMessage(context, l10n.fileNotProfile);
      } on Exception {
        if (context.mounted) showMessage(context, l10n.somethingWrong);
      }
    }

    Future<void> backUp() async {
      final text = await SnapshotCodec(repo.db).export();
      final name = 'household-backup-${Day.of(repo.clock())}.json';
      if (await files.save(name, text) && context.mounted) {
        showMessage(context, l10n.saved);
      }
    }

    Future<void> restore() async {
      final text = await files.open();
      if (text == null || !context.mounted) return;
      final codec = SnapshotCodec(repo.db);
      codec.check(text);
      final replace = await showDialog<bool>(
        context: context,
        builder: (context) => AlertDialog(
          title: Text(l10n.restoreTitle),
          content: Text(l10n.restoreBody),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: Text(l10n.cancel),
            ),
            TextButton(
              onPressed: () => Navigator.pop(context, true),
              child: Text(l10n.restoreReplace),
            ),
            FilledButton(
              onPressed: () => Navigator.pop(context, false),
              child: Text(l10n.restoreMerge),
            ),
          ],
        ),
      );
      if (replace == null) return;
      Future<void> replaceWith(String snapshot) => codec.restore(
        snapshot,
        now: repo.clock().millisecondsSinceEpoch,
        device: repo.deviceId,
      );
      final before = await codec.export();
      await (replace ? replaceWith(text) : codec.merge(text));
      if (!context.mounted) return;
      showMessage(
        context,
        l10n.restored,
        undo: replace ? () => replaceWith(before) : null,
      );
    }

    Future<void> importProfile() async {
      final text = await files.open();
      if (text != null) await change((s) => s.importProfile(text));
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        SectionTitle(l10n.data),
        _Tile(
          icon: Icons.save_alt,
          title: l10n.backUp,
          subtitle: l10n.backUpHelp,
          onTap: () => guarded(backUp),
        ),
        _Tile(
          icon: Icons.settings_backup_restore,
          title: l10n.restore,
          subtitle: l10n.restoreHelp,
          onTap: () => guarded(restore),
        ),
        if (files.canUseFolder) ...[
          _Tile(
            icon: Icons.folder_outlined,
            title: l10n.syncFolder,
            subtitle: folder ?? l10n.syncFolderHelp,
            onTap: () => guarded(() async {
              final path = await files.folder();
              if (path != null) {
                await change((s) => s.copyWith(syncFolder: () => path));
              }
            }),
          ),
          if (folder != null) const _SyncTile(),
        ],
        _Tile(
          icon: Icons.upload_file,
          title: l10n.exportProfile,
          subtitle: l10n.exportProfileHelp,
          onTap: () => guarded(
            () => files.save(
              'household-view.json',
              ref.read(settingsProvider).exportProfile(),
            ),
          ),
        ),
        _Tile(
          icon: Icons.file_open_outlined,
          title: l10n.importProfile,
          onTap: () => guarded(importProfile),
        ),
      ],
    );
  }
}

class _Tile extends StatelessWidget {
  const _Tile({
    required this.icon,
    required this.title,
    this.subtitle,
    required this.onTap,
  });

  final IconData icon;
  final String title;
  final String? subtitle;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => Semantics(
    container: true,
    child: ListTile(
      contentPadding: const EdgeInsets.symmetric(horizontal: 4),
      leading: Icon(icon),
      title: Text(title),
      subtitle: subtitle == null ? null : Text(subtitle!),
      onTap: onTap,
    ),
  );
}

class _SyncTile extends ConsumerWidget {
  const _SyncTile();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final status = ref.watch(syncProvider);
    final at = status.at;
    return ListTile(
      contentPadding: const EdgeInsets.symmetric(horizontal: 4),
      leading: Icon(switch (status.phase) {
        SyncPhase.failed => Icons.sync_problem,
        _ => Icons.sync,
      }),
      title: Text(switch (status.phase) {
        SyncPhase.off || SyncPhase.working => l10n.syncing,
        SyncPhase.failed => l10n.syncFailed,
        SyncPhase.done => l10n.syncedAt(
          at == null ? '' : context.momentText(at),
        ),
      }),
      subtitle: status.unreadable.isEmpty
          ? null
          : Text(l10n.syncUnreadable(status.unreadable.join(', '))),
      onTap: () => ref.read(syncProvider.notifier).syncNow(),
      trailing: TextButton(
        onPressed: () => ref
            .read(settingsProvider.notifier)
            .change((s) => s.copyWith(syncFolder: () => null)),
        child: Text(l10n.turnOff),
      ),
    );
  }
}

class ReminderSection extends ConsumerStatefulWidget {
  const ReminderSection({super.key});

  @override
  ConsumerState<ReminderSection> createState() => _ReminderSectionState();
}

class _ReminderSectionState extends ConsumerState<ReminderSection> {
  late final AppLifecycleListener _lifecycle;
  bool _exact = true;

  @override
  void initState() {
    super.initState();
    // The permission is given on a system screen, so look again afterwards.
    _lifecycle = AppLifecycleListener(onResume: _look);
    _look();
  }

  @override
  void dispose() {
    _lifecycle.dispose();
    super.dispose();
  }

  Future<void> _look() async {
    final notifications = ref.read(notificationsProvider);
    if (!notifications.supported) return;
    final exact = await notifications.exact;
    if (mounted) setState(() => _exact = exact);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final notifications = ref.read(notificationsProvider);
    if (!notifications.supported) return const SizedBox.shrink();
    final on = ref.watch(settingsProvider).reminders;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        SectionTitle(l10n.reminders),
        SwitchListTile(
          contentPadding: const EdgeInsets.symmetric(horizontal: 4),
          title: Text(l10n.remindersOn),
          subtitle: Text(l10n.remindersHelp),
          value: on,
          onChanged: (value) async {
            final allowed = !value || await notifications.askPermission();
            if (!context.mounted) return;
            if (!allowed) {
              showMessage(context, l10n.remindersDenied);
              return;
            }
            await ref
                .read(settingsProvider.notifier)
                .change((s) => s.copyWith(reminders: value));
          },
        ),
        if (on && !_exact)
          _Tile(
            icon: Icons.alarm,
            title: l10n.exactAlarms,
            subtitle: l10n.exactAlarmsHelp,
            onTap: notifications.askExact,
          ),
      ],
    );
  }
}
