import 'package:flutter_test/flutter_test.dart';
import 'package:household_monitor/data/settings.dart';
import 'package:household_monitor/domain/body.dart';
import 'package:household_monitor/domain/day.dart';
import 'package:household_monitor/features/measurements/measurement_chart.dart';

import 'harness.dart';

void main() {
  testWidgets('entering values in Polish shows BMI', (tester) async {
    final app = AppHarness(tester);
    await app.device.member('Ola', birth: Day(1990, 1, 1), sex: Sex.female);
    await app.start(settings: const DeviceSettings(language: 'pl'));
    await app.tapTip('Pomiary');
    await app.type('Waga', '700');
    await app.type('Wzrost', '170');
    await app.tapText('Zapisz');
    expect(find.textContaining('Oczekiwano'), findsOneWidget);
    await app.type('Waga', '65,5');
    await app.tapText('Zapisz');
    expect(find.text('22,7'), findsOneWidget);
    expect(find.text('Waga prawidłowa'), findsOneWidget);
    // Once in the chart and once in the history.
    expect(find.text('Waga: 65,5 kg'), findsNWidgets(2));
  });

  testWidgets('choosing waist and hip adds the ratio', (tester) async {
    final app = AppHarness(tester);
    await app.device.member('Ann', birth: Day(1990, 1, 1), sex: Sex.female);
    await app.start();
    await app.tapTip('Measurements');
    expect(find.text('Waist'), findsNothing);
    await app.tapTip('Choose measurements');
    await app.tapText('Waist');
    await app.tapText('Hip');
    await app.tapText('Save');
    await app.type('Waist', '80');
    await app.type('Hip', '100');
    await app.tapText('Save');
    expect(find.text('0.80'), findsOneWidget);
    expect(find.text('Below the risk threshold'), findsOneWidget);
  });

  testWidgets('the chart shows the chosen value and time', (tester) async {
    final app = AppHarness(tester);
    final ann = await app.device.member('Ann', birth: Day(1990, 1, 1));
    final now = app.device.now;
    for (final (days, weight) in [(500, 80.0), (60, 70.0), (0, 65.0)]) {
      await app.device.repo.saveMeasurements(ann.id, {
        MeasurementType.weight: weight,
        if (days == 500) MeasurementType.height: 170,
      }, now.subtract(Duration(days: days)));
    }
    await app.start();
    await app.tapTip('Measurements');
    await app.tapText('3 months');
    expect(find.text('Weight: 65.0 kg'), findsNWidgets(2));
    final chart = tester.getRect(find.byType(LineChart));
    // The start of the line, where the older value is.
    await tester.tapAt(Offset(chart.left + 40, chart.bottom - 60));
    await tester.pumpAndSettle();
    expect(find.text('Weight: 70.0 kg'), findsNWidgets(2));
    await app.tapText('All');
    await app.tapText('BMI');
    expect(find.text('BMI: 22.5'), findsOneWidget);
    await app.tapText('Height');
    await app.tapText('3 months');
    expect(find.text('Nothing measured in this time'), findsOneWidget);
  });

  testWidgets('both blood pressures share one chart', (tester) async {
    final app = AppHarness(tester);
    final ann = await app.device.member('Ann');
    const pressure = {
      MeasurementType.systolic: 121.0,
      MeasurementType.diastolic: 79.0,
    };
    await app.device.repo.saveMember(
      id: ann.id,
      name: 'Ann',
      color: 0,
      tracked: pressure.keys.toSet(),
    );
    await app.device.repo.saveMeasurements(ann.id, pressure, app.device.now);
    await app.start();
    await app.tapTip('Measurements');
    expect(find.text('Blood pressure'), findsOneWidget);
    expect(find.text('Blood pressure, upper: 121 mmHg'), findsNWidgets(2));
    expect(find.text('Blood pressure, lower: 79 mmHg'), findsNWidgets(2));
  });
}
