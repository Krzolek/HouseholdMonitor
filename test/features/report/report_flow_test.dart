import 'package:flutter_test/flutter_test.dart';
import 'package:household_monitor/data/files.dart';
import 'package:household_monitor/domain/day.dart';

import '../data_flow_test.dart' show FakeFiles;
import '../harness.dart';

void main() {
  testWidgets('a report is saved from the page of a person', (tester) async {
    final files = FakeFiles();
    final app = AppHarness(
      tester,
      overrides: [fileDialogsProvider.overrideWithValue(files)],
    );
    final ann = await app.device.member('Ann', birth: Day(1988, 5, 2));
    final plan = await app.device.plan(ann, 'Iron');
    await app.device.take(plan, slotId: 'slot8');
    await app.start();
    await app.tapText('Ann');
    await app.tapTip('Report for a doctor');
    await app.tapText('3 months');
    expect(find.text('Oct 10, 2025'), findsOneWidget);
    // Reading the fonts is real work, which simulated time does not wait for.
    await tester.runAsync(() async {
      await tester.tap(find.text('Save as PDF'));
      for (var i = 0; i < 100 && files.savedBytes == null; i++) {
        await tester.pump();
        await Future<void>.delayed(const Duration(milliseconds: 50));
      }
    });
    await tester.pumpAndSettle();
    expect(String.fromCharCodes(files.savedBytes!.take(5)), '%PDF-');
    expect(find.text('Saved'), findsOneWidget);
  });
}
