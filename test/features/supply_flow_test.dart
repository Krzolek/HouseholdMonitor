import 'package:flutter_test/flutter_test.dart';
import 'package:household_monitor/data/settings.dart';
import 'package:household_monitor/domain/day.dart';
import 'package:household_monitor/domain/schedule.dart';

import 'harness.dart';

void main() {
  testWidgets('typing suggests names, and stock is followed', (tester) async {
    final app = AppHarness(tester);
    await app.start();
    await app.tapTip('Medicine bank');
    await app.tapText('Add');
    await app.type('Medicine name', 'ibupro');
    expect(find.text('Ibuprofen'), findsOneWidget);
    await app.type('Medicine name', 'magnes');
    await app.tapText('Magnesium');
    await app.scrollTo('Add a package');
    await app.type('Left now', '10');
    await app.tapText('Add a package');
    await app.type('How much is in it', '30');
    await app.tapText('Add');
    await app.tapText('Save');
    expect(find.textContaining('In stock: 40 tablets'), findsOneWidget);
    final saved =
        (await app.device.db.select(app.device.db.medicines).get()).single;
    expect(saved.name, 'Magnesium');
    expect(saved.kind, MedicineKind.supplement);
  });

  testWidgets('low stock shows on the first screen and leads to the fix', (
    tester,
  ) async {
    final app = AppHarness(tester);
    final plan = await app.device.plan(await app.device.member('Ann'), 'Iron');
    await app.device.count(plan, 14);
    app.device.now = app.device.now.add(const Duration(minutes: 5));
    await app.start();
    await app.tapTip('Mark as taken: Iron');
    // A planned dose was already counted on, so the date stays.
    expect(find.text('Runs out on Jan 24, 2026'), findsOneWidget);
    await app.tapText('Runs out on Jan 24, 2026');
    await app.scrollTo('Add a package');
    await app.tapText('Add a package');
    await app.type('How much is in it', '60');
    app.device.now = app.device.now.add(const Duration(minutes: 1));
    await app.tapText('Add');
    await app.tapText('Save');
    expect(find.textContaining('Runs out'), findsNothing);
    final left = await app.device.repo.left();
    expect(left[plan.medicineId]?.amount, 73);
  });

  testWidgets('the name of a person opens their medicines', (tester) async {
    final app = AppHarness(tester);
    await app.device.plan(await app.device.member('Ann'), 'Iron');
    await app.start();
    await app.tapText('Ann');
    expect(find.text('Medicines and supplements'), findsOneWidget);
    await app.tapText('Iron');
    expect(find.text('Edit plan'), findsOneWidget);
  });

  testWidgets('the giver is an adult or an added name', (tester) async {
    final app = AppHarness(tester);
    final ben = await app.device.member('Ben', birth: Day(2020, 3, 9));
    await app.device.member('Ann', birth: Day(1988, 5, 2));
    await app.device.member('Dan');
    await app.device.plan(ben, 'Iron');
    await app.device.plan(ben, 'Zinc');
    await app.start(
      settings: const DeviceSettings(language: 'en', giverName: 'Ann'),
    );
    await app.tapText('Iron');
    await app.tapText('Given by');
    expect(find.text('Dan'), findsWidgets);
    // Ben has his card on the page behind, but is not in the list.
    expect(find.text('Ben'), findsOneWidget);
    await app.tapText('Someone else…');
    await app.tapText('Cancel');
    expect(find.text('Ann'), findsWidgets);
    await app.tapText('Given by');
    await app.tapText('Someone else…');
    await app.type('Name', 'Granny');
    await app.tapText('Add');
    await app.tapText('Taken');
    expect((await app.device.logsToday()).single.givenBy, 'Granny');

    await app.tapText('Zinc');
    await app.tapText('Given by');
    await app.tapText('Granny');
    await app.tapText('Taken');
    expect(
      [for (final l in await app.device.logsToday()) l.givenBy],
      ['Granny', 'Granny'],
    );
  });

  testWidgets('a failed save scrolls to the error', (tester) async {
    final app = AppHarness(tester);
    await app.start();
    await app.tapTip('Medicine bank');
    await app.tapText('Add');
    await app.scrollTo('Expiry date (optional)');
    await app.tapText('Expiry date (optional)');
    await app.tapText('Cancel');
    expect(find.text('Required').hitTestable(), findsNothing);
    await app.tapText('Save');
    expect(find.text('Required').hitTestable(), findsOneWidget);
  });
}
