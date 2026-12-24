import 'dart:async';

import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../data/sync.dart';
import '../../providers.dart';
import '../medicines/supply.dart';
import '../shared/format.dart';
import 'notifier.dart';
import 'upcoming.dart';

/// Keeps the planned notifications in step with plans and recorded doses, and
/// keeps sync running. Sits just inside the app, where texts are available.
class BackgroundWork extends ConsumerStatefulWidget {
  const BackgroundWork({super.key, required this.child});

  final Widget child;

  @override
  ConsumerState<BackgroundWork> createState() => _BackgroundWorkState();
}

class _BackgroundWorkState extends ConsumerState<BackgroundWork> {
  late final AppLifecycleListener _lifecycle;
  Timer? _soon;
  Future<void> _last = Future.value();

  @override
  void initState() {
    super.initState();
    _lifecycle = AppLifecycleListener(
      onResume: () {
        ref.invalidate(nowProvider);
        ref.read(syncProvider.notifier).syncNow();
        _plan();
      },
    );
  }

  @override
  void dispose() {
    _soon?.cancel();
    _lifecycle.dispose();
    super.dispose();
  }

  void _plan() {
    if (!ref.read(notificationsProvider).supported) return;
    _soon?.cancel();
    _soon = Timer(const Duration(milliseconds: 500), () {
      // One at a time, so that two updates cannot mix.
      _last = _last.then((_) => _replace()).catchError((Object error) {
        debugPrint('Reminders were not updated: $error');
      });
    });
  }

  Future<void> _replace() async {
    if (!mounted) return;
    final notifications = ref.read(notificationsProvider);
    final l10n = context.l10n;
    final plans = ref.read(plansProvider).value;
    final members = ref.read(membersProvider).value;
    final names = ref.read(medicineNamesProvider).value;
    final logs = ref.read(logsProvider(ref.read(todayProvider))).value;
    final settings = ref.read(settingsProvider);
    final supplies = ref.read(suppliesProvider);
    final today = ref.read(todayProvider);
    final on = settings.reminders;
    if (plans == null || members == null || names == null || logs == null) {
      return;
    }
    final planned = <PlannedNotification>[];
    if (on) {
      final now = ref.read(repositoryProvider).clock();
      for (final r in upcomingReminders(now, plans, logs)) {
        planned.add(
          PlannedNotification(
            r.at,
            l10n.reminderTitle,
            [
              for (final m in members)
                if (r.doses.any((d) => d.$1.memberId == m.id))
                  '${m.name}: ${[for (final (plan, revision, slot) in r.doses)
                    if (plan.memberId == m.id) '${names[plan.medicineId]?.name ?? ''} ${context.doseText(slot.amount, revision.unit)}'].join(', ')}',
            ].join('\n'),
          ),
        );
      }
      final alerts = supplyReminders(now, supplies, settings.warnDays);
      for (final MapEntry(key: at, value: items) in alerts.entries) {
        planned.add(
          PlannedNotification(
            at,
            l10n.supplyReminderTitle,
            [
              for (final i in items)
                '${i.supply.medicine.name}: '
                    '${i.expires == null ? context.lowText(i.supply) : context.expiryText(i.expires!, today)}',
            ].join('\n'),
            supply: true,
          ),
        );
      }
    }
    await notifications.replaceAll(
      planned,
      channel: l10n.reminders,
      supplyChannel: l10n.stockTitle,
    );
  }

  @override
  Widget build(BuildContext context) {
    ref.watch(syncProvider.select((s) => s.phase));
    if (ref.read(notificationsProvider).supported) {
      ref.watch(plansProvider);
      ref.watch(membersProvider);
      ref.watch(medicineNamesProvider);
      ref.watch(logsProvider(ref.watch(todayProvider)));
      ref.watch(suppliesProvider);
      ref.watch(
        settingsProvider.select((s) => (s.reminders, s.language, s.warnDays)),
      );
      _plan();
    }
    return widget.child;
  }
}
