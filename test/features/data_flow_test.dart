import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:household_monitor/data/files.dart';
import 'package:household_monitor/features/reminders/notifier.dart';

import 'harness.dart';

class FakeFiles implements FileDialogs {
  String? saved;
  String? toOpen;

  @override
  bool get canUseFolder => true;
  @override
  Future<String?> folder() async => null;
  @override
  Future<String?> open() async => toOpen;
  @override
  Future<bool> save(String name, String text) async {
    saved = text;
    return true;
  }
}

class FakeNotifications implements Notifications {
  List<PlannedNotification> planned = [];
  bool allowed = true;

  @override
  bool get supported => true;
  @override
  Future<bool> askPermission() async => allowed;
  @override
  Future<void> askExact() async {}
  @override
  Future<bool> get exact async => false;
  @override
  Future<void> replaceAll(
    List<PlannedNotification> planned, {
    required String channel,
  }) async => this.planned = planned;
}

void main() {
  Future<void> openSettings(AppHarness app) async {
    await app.tapTip('More');
    await app.tapText('Settings');
  }

  testWidgets('backup, replace, and undo', (tester) async {
    final files = FakeFiles();
    final app = AppHarness(
      tester,
      overrides: [fileDialogsProvider.overrideWithValue(files)],
    );
    await app.device.member('Ann');
    await app.start();
    await openSettings(app);
    await app.tapText('Save a backup file');
    files.toOpen = files.saved;
    await app.device.member('Bob');

    await app.tapText('Open a backup file');
    await app.tapText('Replace');
    expect(await app.device.memberNames(), ['Ann']);
    await app.tapText('Undo');
    expect(await app.device.memberNames(), ['Ann', 'Bob']);

    files.toOpen = 'not a backup';
    await app.tapText('Open a backup file');
    expect(find.textContaining('Nothing was changed'), findsOneWidget);
  });

  testWidgets('reminders follow plans and recorded doses', (tester) async {
    final notifications = FakeNotifications();
    final app = AppHarness(tester, notifications: notifications);
    await app.device.plan(await app.device.member('Ann'), 'Iron', hours: [20]);
    await app.start();
    Future<void> settle() async {
      await tester.pump(const Duration(seconds: 1));
      await tester.pumpAndSettle();
    }

    await settle();
    expect(notifications.planned, isEmpty);

    await openSettings(app);
    notifications.allowed = false;
    await app.tapText('Remind on this device');
    await settle();
    expect(notifications.planned, isEmpty);
    notifications.allowed = true;
    await app.tapText('Remind on this device');
    await settle();
    expect(find.text('Allow exact times'), findsOneWidget);
    // Screen readers must find the heading apart from the button below it.
    final semantics = tester.ensureSemantics();
    await tester.pumpAndSettle();
    expect(find.bySemanticsLabel('Reminders'), findsOneWidget);
    semantics.dispose();
    expect(notifications.planned, hasLength(14));
    expect(notifications.planned.first.at, DateTime(2026, 1, 10, 20));
    expect(notifications.planned.first.body, 'Ann: Iron 1 tablet');

    tester.state<NavigatorState>(find.byType(Navigator).first).pop();
    await tester.pumpAndSettle();
    await app.tapTip('Mark as taken: Iron');
    await settle();
    expect(notifications.planned.first.at, DateTime(2026, 1, 11, 20));
  });
}
