import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:household_monitor/data/settings.dart';

import 'harness.dart';

void main() {
  const on = DeviceSettings(language: 'en', appLock: true);

  Future<void> leaveFor(AppHarness app, Duration time) async {
    for (final s in [
      AppLifecycleState.inactive,
      AppLifecycleState.hidden,
      AppLifecycleState.paused,
    ]) {
      app.tester.binding.handleAppLifecycleStateChanged(s);
    }
    app.device.now = app.device.now.add(time);
    for (final s in [
      AppLifecycleState.hidden,
      AppLifecycleState.inactive,
      AppLifecycleState.resumed,
    ]) {
      app.tester.binding.handleAppLifecycleStateChanged(s);
    }
    await app.tester.pumpAndSettle();
  }

  testWidgets('nothing shows until unlocked', (tester) async {
    final app = AppHarness(tester);
    await app.device.member('Ann');
    app.lock.opens = false;
    await app.start(settings: on);
    expect(find.text('Locked'), findsOneWidget);
    expect(find.text('Ann'), findsNothing);
    expect(app.lock.hidden, isTrue);
    app.lock.opens = true;
    await app.tapText('Unlock');
    expect(find.text('Ann'), findsOneWidget);
  });

  testWidgets('locks after a minute away and keeps what was typed', (
    tester,
  ) async {
    final app = AppHarness(tester);
    await app.start(settings: on);
    await app.tapText('Add person');
    await app.type('Name', 'Ann');
    await leaveFor(app, const Duration(seconds: 30));
    expect(find.text('Ann'), findsOneWidget);
    app.lock.opens = false;
    await leaveFor(app, const Duration(minutes: 2));
    expect(find.text('Locked'), findsOneWidget);
    expect(find.text('Ann'), findsNothing);
    app.lock.opens = true;
    await app.tapText('Unlock');
    expect(find.text('Ann'), findsOneWidget);
  });

  testWidgets('turning it on or off needs the device check', (tester) async {
    final app = AppHarness(tester);
    await app.start();
    expect(app.lock.asked, 0);
    await app.tapTip('Settings');
    await app.scrollTo('Lock the app');
    app.lock.exists = false;
    await app.tapText('Lock the app');
    expect(find.textContaining('First set up a screen lock'), findsOneWidget);
    app.lock.exists = true;
    app.lock.opens = false;
    await app.tapText('Lock the app');
    expect(app.lock.hidden, isFalse);
    app.lock.opens = true;
    await app.tapText('Lock the app');
    expect(app.lock.hidden, isTrue);
    app.lock.opens = false;
    await app.tapText('Lock the app');
    expect(app.lock.hidden, isTrue);
    // Without a device lock there is nothing to ask for, so it opens.
    app.lock.exists = false;
    await app.restart();
    expect(find.text('Locked'), findsNothing);
  });

  test('a view profile cannot turn the lock off', () {
    final profile = const DeviceSettings(language: 'pl')
        .exportProfile()
        .replaceFirst('"view":{', '"view":{"appLock":false,');
    final loaded = on.importProfile(profile);
    expect(loaded.language, 'pl');
    expect(loaded.appLock, isTrue);
  });
}
