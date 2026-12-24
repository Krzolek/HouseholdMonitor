import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../providers.dart';
import '../shared/format.dart';
import '../shared/widgets.dart';
import 'device_lock.dart';

/// Covers the whole app until the device's owner is confirmed, when that is
/// turned on. Pages stay open underneath, so nothing typed is lost.
class AppLock extends ConsumerStatefulWidget {
  const AppLock({super.key, required this.child});

  /// Leaving for less than this, such as to choose a file, does not lock.
  static const grace = Duration(minutes: 1);

  final Widget child;

  @override
  ConsumerState<AppLock> createState() => _AppLockState();
}

class _AppLockState extends ConsumerState<AppLock> {
  late final AppLifecycleListener _lifecycle;
  late bool _locked = ref.read(settingsProvider).appLock;
  DateTime? _left;
  bool _asking = false;

  @override
  void initState() {
    super.initState();
    _lifecycle = AppLifecycleListener(onHide: _onHide, onShow: _onShow);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _hideInRecents(ref.read(settingsProvider).appLock);
      if (_locked) _ask();
    });
  }

  @override
  void dispose() {
    _lifecycle.dispose();
    super.dispose();
  }

  void _hideInRecents(bool hide) =>
      unawaited(ref.read(deviceLockProvider).hideInRecents(hide));

  // The first moment counts: while the check is open, more may follow.
  void _onHide() => _left ??= ref.read(repositoryProvider).clock();

  void _onShow() {
    final left = _left;
    _left = null;
    if (left == null || _locked || !ref.read(settingsProvider).appLock) return;
    final away = ref.read(repositoryProvider).clock().difference(left);
    // A clock that was set back must not keep the app open.
    if (away.isNegative || away >= AppLock.grace) {
      setState(() => _locked = true);
      _ask();
    }
  }

  Future<void> _ask() async {
    if (_asking || !mounted) return;
    _asking = true;
    final l10n = context.l10n;
    final lock = ref.read(deviceLockProvider);
    try {
      // Removing the device's own lock needs its PIN, so whoever did that may
      // come in. Otherwise the data would be out of reach for good.
      final open =
          !await lock.available ||
          await lock.unlock(reason: l10n.unlockReason, cancel: l10n.cancel);
      if (open && mounted) setState(() => _locked = false);
    } finally {
      _asking = false;
    }
  }

  @override
  Widget build(BuildContext context) {
    ref.listen(settingsProvider.select((s) => s.appLock), (_, on) {
      _hideInRecents(on);
    });
    return Stack(
      fit: StackFit.expand,
      children: [
        // Neither drawn, nor read aloud, nor reachable by keyboard.
        ExcludeFocus(
          excluding: _locked,
          child: Offstage(offstage: _locked, child: widget.child),
        ),
        if (_locked)
          Material(
            child: SafeArea(
              child: Center(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  spacing: 16,
                  children: [
                    const Icon(Icons.lock_outline, size: 48),
                    Text(
                      context.l10n.locked,
                      style: Theme.of(context).textTheme.titleLarge,
                    ),
                    FilledButton(
                      onPressed: _ask,
                      child: Text(context.l10n.unlock),
                    ),
                  ],
                ),
              ),
            ),
          ),
      ],
    );
  }
}

/// Turns the lock on or off. Both need the device's own check, so that nobody
/// locks themselves out and nobody else turns it off.
class AppLockSwitch extends ConsumerWidget {
  const AppLockSwitch({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    return SwitchListTile(
      contentPadding: const EdgeInsets.symmetric(horizontal: 4),
      title: Text(l10n.appLock),
      subtitle: Text(l10n.appLockHelp),
      value: ref.watch(settingsProvider).appLock,
      onChanged: (on) async {
        final lock = ref.read(deviceLockProvider);
        if (await lock.available) {
          final confirmed = await lock.unlock(
            reason: on ? l10n.turnOnLockReason : l10n.unlockReason,
            cancel: l10n.cancel,
          );
          if (!confirmed) return;
        } else if (on) {
          if (context.mounted) showMessage(context, l10n.appLockMissing);
          return;
        }
        if (!context.mounted) return;
        await ref
            .read(settingsProvider.notifier)
            .change((s) => s.copyWith(appLock: on));
      },
    );
  }
}
