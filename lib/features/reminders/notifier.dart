import 'package:flutter/foundation.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:timezone/timezone.dart' as tz;

class PlannedNotification {
  const PlannedNotification(
    this.at,
    this.title,
    this.body, {
    this.supply = false,
  });

  final DateTime at;
  final String title;
  final String body;

  /// About stock or expiry, not a dose.
  final bool supply;
}

/// The device's notifications. Replaced in tests.
abstract interface class Notifications {
  bool get supported;
  Future<bool> askPermission();
  Future<bool> get exact;
  Future<void> askExact();
  Future<void> replaceAll(
    List<PlannedNotification> planned, {
    required String channel,
    required String supplyChannel,
  });
}

class DeviceNotifications implements Notifications {
  final _plugin = FlutterLocalNotificationsPlugin();
  Future<void>? _ready;

  AndroidFlutterLocalNotificationsPlugin? get _android => _plugin
      .resolvePlatformSpecificImplementation<
        AndroidFlutterLocalNotificationsPlugin
      >();

  Future<void> _start() => _ready ??= _plugin.initialize(
    settings: const InitializationSettings(
      android: AndroidInitializationSettings('ic_notification'),
    ),
  );

  @override
  bool get supported => defaultTargetPlatform == TargetPlatform.android;

  @override
  Future<bool> askPermission() async {
    await _start();
    return await _android?.requestNotificationsPermission() ?? false;
  }

  @override
  Future<bool> get exact async {
    await _start();
    return await _android?.canScheduleExactNotifications() ?? false;
  }

  @override
  Future<void> askExact() async {
    await _start();
    await _android?.requestExactAlarmsPermission();
  }

  @override
  Future<void> replaceAll(
    List<PlannedNotification> planned, {
    required String channel,
    required String supplyChannel,
  }) async {
    await _start();
    // Only those still to come. One already showing stays until it is read.
    await _plugin.cancelAllPendingNotifications();
    final mode = await exact
        ? AndroidScheduleMode.exactAllowWhileIdle
        : AndroidScheduleMode.inexactAllowWhileIdle;
    for (final n in planned) {
      await _plugin.zonedSchedule(
        // The same minute always has the same id, apart for each kind.
        id: n.at.millisecondsSinceEpoch ~/ 60000 + (n.supply ? 1000000000 : 0),
        scheduledDate: tz.TZDateTime.from(n.at, tz.UTC),
        title: n.title,
        body: n.body,
        androidScheduleMode: mode,
        notificationDetails: NotificationDetails(
          android: AndroidNotificationDetails(
            n.supply ? 'supplies' : 'doses',
            n.supply ? supplyChannel : channel,
            importance: n.supply
                ? Importance.defaultImportance
                : Importance.high,
            priority: n.supply ? Priority.defaultPriority : Priority.high,
            category: AndroidNotificationCategory.reminder,
            // Hides names and medicines on a locked screen.
            visibility: NotificationVisibility.private,
            styleInformation: BigTextStyleInformation(n.body),
          ),
        ),
      );
    }
  }
}

final notificationsProvider = Provider<Notifications>(
  (ref) => DeviceNotifications(),
);
