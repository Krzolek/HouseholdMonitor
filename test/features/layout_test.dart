import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:household_monitor/data/settings.dart';
import 'package:household_monitor/domain/body.dart';
import 'package:household_monitor/domain/day.dart';

import 'harness.dart';

/// Opens every screen where space is tight. Text that does not fit fails.
void main() {
  for (final (language, size, scale) in [
    ('en', const Size(320, 640), 1.0),
    ('pl', const Size(360, 720), 1.6),
    ('pl', const Size(1280, 800), 1.0),
  ]) {
    testWidgets('$language ${size.width.toInt()} at $scale', (tester) async {
      final app = AppHarness(tester);
      tester.platformDispatcher.textScaleFactorTestValue = scale;
      addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
      final ann = await app.device.member('Anna Maria Kowalska-Nowakowska');
      final plan = await app.device.plan(
        ann,
        'Witamina D3 z bardzo długą nazwą handlową',
        hours: [8, 9, 20],
      );
      await app.device.take(plan, slotId: 'slot8');
      final syrup = await app.device.plan(
        ann,
        'Syrop',
        onDemand: true,
        minGapMinutes: 60,
      );
      await app.device.count(plan, 3);
      await app.device.count(syrup, 1);
      await app.device.repo.saveMember(
        id: ann.id,
        name: ann.name,
        color: 0,
        tracked: MeasurementType.values.toSet(),
      );
      for (final days in [300, 100, 0]) {
        await app.device.repo.saveMeasurements(ann.id, {
          for (final t in MeasurementType.values)
            t: (t.min + t.max) / 2 + days / 50,
        }, app.device.now.subtract(Duration(days: days)));
      }
      await app.device.addBox(plan, 1000, expires: Day(2025, 1, 31));
      await app.start(
        settings: DeviceSettings(language: language),
        size: size,
      );
      final pl = language == 'pl';
      Future<void> back() async {
        tester.state<NavigatorState>(find.byType(Navigator).first).pop();
        await tester.pumpAndSettle();
      }

      await app.tapText(pl ? 'Podaj' : 'Give');
      await tester.tapAt(const Offset(5, 5));
      await tester.pumpAndSettle();
      await app.tapTip(pl ? 'Pomiary' : 'Measurements');
      await app.scrollTo(pl ? 'Ciśnienie krwi' : 'Blood pressure');
      await app.tapText(pl ? 'Ciśnienie krwi' : 'Blood pressure');
      await app.scrollTo(pl ? 'Historia' : 'History');
      await back();
      for (final page
          in pl
              ? ['Osoby', 'Apteczka', 'Ustawienia']
              : ['People', 'Medicine bank', 'Settings']) {
        await app.tapTip(pl ? 'Więcej' : 'More');
        await app.tapText(page);
        if (page == 'Osoby' || page == 'People') {
          await app.tapText(ann.name);
          await app.tapText('Syrop');
          await back();
          await app.tapTip(pl ? 'Raport dla lekarza' : 'Report for a doctor');
          await back();
          await back();
        }
        if (page == 'Apteczka' || page == 'Medicine bank') {
          await app.tapText('Syrop');
          await app.scrollTo(pl ? 'Dodaj opakowanie' : 'Add a package');
          await app.tapText(pl ? 'Dodaj opakowanie' : 'Add a package');
          await back();
          await back();
        }
        await back();
      }
    });
  }
}
