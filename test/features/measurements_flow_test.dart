import 'package:flutter_test/flutter_test.dart';
import 'package:household_monitor/data/settings.dart';
import 'package:household_monitor/domain/body.dart';
import 'package:household_monitor/domain/day.dart';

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
    expect(find.text('Waga: 65,5 kg'), findsOneWidget);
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
}
