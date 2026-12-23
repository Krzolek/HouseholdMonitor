import 'package:flutter_test/flutter_test.dart';
import 'package:household_monitor/data/settings.dart';
import 'package:household_monitor/domain/amount.dart';
import 'package:household_monitor/domain/day.dart';
import 'package:household_monitor/domain/schedule.dart';

import 'harness.dart';

void main() {
  testWidgets('from an empty app to a ticked dose', (tester) async {
    final app = AppHarness(tester);
    await app.start();
    await app.tapText('Add person');
    await app.type('Name', 'Ann');
    await app.tapText('Save');
    await app.tapText('Add medicine');
    await app.tapText('Choose from the bank');
    await app.tapText('New medicine or supplement');
    await app.type('Medicine name', 'Vitamin D');
    await app.type('Amount', '1/2');
    await app.tapText('2× a day');
    await app.tapText('Save');
    await app.tapText('Save');
    expect(find.text('Vitamin D'), findsNWidgets(2));
    expect(find.textContaining('½ tablet'), findsNWidgets(2));
    expect(find.text('0 of 2'), findsOneWidget);

    await app.tapTip('Mark as taken: Vitamin D');
    expect(find.text('1 of 2'), findsOneWidget);
    expect(find.textContaining('Taken 12:00 PM'), findsOneWidget);

    await app.tapText('Undo');
    expect(find.text('0 of 2'), findsOneWidget);
  });

  testWidgets('take all, skip, and change a dose', (tester) async {
    final app = AppHarness(tester);
    final ann = await app.device.member('Ann');
    await app.device.plan(ann, 'Iron');
    await app.device.plan(ann, 'Zinc');
    final evening = await app.device.plan(ann, 'Magnesium', hours: [20]);
    await app.start(
      settings: const DeviceSettings(language: 'en', giverName: 'Dad'),
    );
    await app.tapTip('Take all: morning');
    expect(find.text('2 of 3'), findsOneWidget);
    expect(find.textContaining('by Dad'), findsNWidgets(2));

    await app.tapText('Magnesium');
    await app.type('Amount', 'x');
    await app.tapText('Taken');
    expect(find.textContaining('Use a number'), findsOneWidget);
    await app.type('Amount', '1,5');
    await app.type('Note', 'felt unwell');
    await app.tapText('Taken');
    expect(find.text('All done'), findsOneWidget);
    expect(find.textContaining('1½ tablets'), findsOneWidget);
    final logs = await app.device.logsToday();
    final log = logs.singleWhere((l) => l.planId == evening.id);
    expect(log.amount, Amount(3, 2));
    expect(log.note, 'felt unwell');

    await app.tapTip('Undo: Iron');
    expect(find.text('2 of 3'), findsOneWidget);
  });

  testWidgets('skipping from the menu', (tester) async {
    final app = AppHarness(tester);
    await app.device.plan(await app.device.member('Ann'), 'Iron');
    await app.start();
    await app.tapTip('More: Iron');
    await app.tapText('Skip');
    expect(find.textContaining('Skipped'), findsOneWidget);
  });

  testWidgets('on-demand doses show the last one and warn', (tester) async {
    final app = AppHarness(tester);
    await app.device.plan(
      await app.device.member('Ann'),
      'Fever syrup',
      onDemand: true,
      minGapMinutes: 360,
    );
    await app.start();
    expect(find.textContaining('Not taken in the last 14 days'), findsOne);
    await app.tapText('Give');
    await app.tapText('Save');
    app.device.now = app.device.now.add(const Duration(hours: 2, minutes: 5));
    await app.restart();
    expect(find.textContaining('Last: 2 h 5 min ago'), findsOneWidget);
    expect(find.textContaining('Too soon'), findsOneWidget);

    await app.tapText('Give');
    expect(find.text('Record anyway'), findsOneWidget);
    await app.tapText('Record anyway');
    final logs = await app.device.logsToday();
    expect(logs, hasLength(2));
  });

  testWidgets('a dose recorded on two devices is pointed out', (tester) async {
    final app = AppHarness(tester);
    final plan = await app.device.plan(await app.device.member('Ann'), 'Iron');
    for (var i = 0; i < 2; i++) {
      final id = await app.device.take(plan);
      await app.device.db.customStatement(
        "UPDATE dose_logs SET slot_id = 'slot8' WHERE id = ?",
        [id],
      );
    }
    await app.start();
    expect(find.textContaining('Recorded twice'), findsOneWidget);
  });

  testWidgets('the chosen view is remembered', (tester) async {
    final app = AppHarness(tester);
    await app.device.plan(await app.device.member('Ann'), 'Iron');
    await app.device.plan(await app.device.member('Bob'), 'Zinc');
    await app.start();
    expect(find.text('Iron'), findsOneWidget);
    expect(find.text('Zinc'), findsOneWidget);
    await app.tapText('One person');
    await app.tapText('Bob');
    await app.restart();
    expect(find.text('Iron'), findsNothing);
    expect(find.text('Zinc'), findsOneWidget);
  });

  testWidgets('editing a plan leaves yesterday alone', (tester) async {
    final app = AppHarness(tester);
    final ann = await app.device.member('Ann');
    final now = app.device.now;
    app.device.now = now.subtract(const Duration(days: 3));
    final plan = await app.device.plan(ann, 'Iron');
    app.device.now = now;
    await app.start();
    await app.tapTip('More');
    await app.tapText('People');
    await app.tapText('Ann');
    await app.tapText('Iron');
    await app.type('Amount', '2');
    await app.tapText('Save');
    final saved = (await app.device.plans()).single;
    expect(saved.id, plan.id);
    final today = Day.of(now);
    Amount on(Day day) => saved.schedule.slotsOn(day).single.amount;
    expect(on(today.addDays(-1)), Amount.one);
    expect(on(today), Amount(2));
    expect(saved.schedule.slotsOn(today).single.id, 'slot8');
  });

  testWidgets('chosen weekdays must not be empty', (tester) async {
    final app = AppHarness(tester);
    final ann = await app.device.member('Ann');
    await app.device.plan(ann, 'Iron');
    await app.start();
    await app.tapTip('More');
    await app.tapText('People');
    await app.tapText('Ann');
    await app.tapText('Iron');
    await app.tapText('Every day');
    await app.tapText('Chosen weekdays');
    await app.tapText('Save');
    expect(find.text('Choose at least one day'), findsOneWidget);
    await app.tapText('Tue');
    await app.tapText('Save');
    final saved = (await app.device.plans()).single;
    expect(saved.schedule.latest.recurrence, Recurrence.weekdays);
    expect(saved.schedule.latest.weekdays, {2});
  });
}
