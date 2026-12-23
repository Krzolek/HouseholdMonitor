import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:household_monitor/app.dart';
import 'package:household_monitor/data/settings.dart';
import 'package:household_monitor/providers.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../data/fixtures.dart';

/// Runs the whole app on a phone-sized screen with an in-memory database.
class AppHarness {
  AppHarness(this.tester);

  final WidgetTester tester;
  final device = TestDevice('phone');

  Future<void> start({
    DeviceSettings settings = const DeviceSettings(language: 'en'),
    Size size = const Size(400, 850),
  }) async {
    tester.view.physicalSize = size;
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    addTearDown(device.db.close);
    SharedPreferences.setMockInitialValues({});
    final store = await SettingsStore.open();
    await store.save(settings);
    await restart();
  }

  /// Starts the app again with what was stored on the device.
  Future<void> restart() async {
    final store = await SettingsStore.open();
    await tester.pumpWidget(
      ProviderScope(
        key: UniqueKey(),
        overrides: [
          settingsStoreProvider.overrideWithValue(store),
          repositoryProvider.overrideWithValue(device.repo),
        ],
        child: const HouseholdApp(),
      ),
    );
    await tester.pumpAndSettle();
  }

  Future<void> tap(Finder finder) async {
    await tester.ensureVisible(finder);
    await tester.pumpAndSettle();
    await tester.tap(finder);
    await tester.pumpAndSettle();
  }

  Future<void> tapText(String text) => tap(find.text(text).last);
  Future<void> tapTip(String tip) => tap(find.byTooltip(tip).first);

  Future<void> type(String label, String text) async {
    final field = find.widgetWithText(EditableText, label).evaluate().isNotEmpty
        ? find.widgetWithText(EditableText, label)
        : find.ancestor(
            of: find.text(label),
            matching: find.byWidgetPredicate(
              (w) => w.runtimeType.toString() == 'TextField',
            ),
          );
    await tester.ensureVisible(field.first);
    await tester.enterText(field.first, text);
    await tester.pumpAndSettle();
  }
}
