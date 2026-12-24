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
    await app.tapText('Add a package');
    await app.tapText('Add');
    expect(find.text('Enter an amount or an expiry date'), findsOneWidget);
    for (final amount in ['10', '30']) {
      if (amount == '30') await app.tapText('Add a package');
      await app.type('How much is in it (optional)', amount);
      await app.tapText('Add');
    }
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
    await app.type('How much is in it (optional)', '60');
    app.device.now = app.device.now.add(const Duration(minutes: 1));
    await app.tapText('Add');
    await app.tapText('Save');
    expect(find.textContaining('Runs out'), findsNothing);
    final boxes = (await app.device.repo.boxes())[plan.medicineId]!;
    expect([for (final b in boxes) b.amount], [13, 60]);
  });

  testWidgets('an expired package is pointed out and thrown away', (
    tester,
  ) async {
    final app = AppHarness(tester);
    final plan = await app.device.plan(
      await app.device.member('Ann'),
      'Iron',
      onDemand: true,
    );
    await app.device.addBox(plan, 40, expires: Day(2027, 5, 31));
    await app.device.addBox(plan, 6, expires: Day(2025, 12, 31));
    await app.start();
    await app.tapText('Expired on Dec 31, 2025');
    await app.scrollTo('Add a package');
    await app.tapText('40 tablets');
    await app.type('How much is left', '39');
    await app.tapText('OK');
    expect(find.text('6 tablets'), findsOneWidget);
    await app.tap(find.byTooltip('Delete').first);
    await app.tapText('Save');
    expect(find.textContaining('Expired'), findsNothing);
    final boxes = (await app.device.repo.boxes())[plan.medicineId]!;
    expect([for (final b in boxes) b.amount], [39]);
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
    await app.scrollTo('Add a package');
    expect(find.text('Required').hitTestable(), findsNothing);
    await app.tapText('Save');
    expect(find.text('Required').hitTestable(), findsOneWidget);
  });
}
