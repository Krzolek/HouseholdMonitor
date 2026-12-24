import 'package:flutter_test/flutter_test.dart';

import 'harness.dart';

void main() {
  testWidgets('a new medicine goes to several people at once', (tester) async {
    final app = AppHarness(tester);
    await app.device.member('Ann');
    await app.device.member('Ben');
    await app.device.member('Cat');
    await app.start();
    await app.tapTip('Medicine bank');
    await app.tapText('Add');
    await app.type('Medicine name', 'Omega');
    await app.type('Amount', '2');
    await app.tapText('2× a day');
    await app.scrollTo('Who takes it');
    await app.tapText('Ann');
    await app.tapText('Cat');
    await app.tapText('Save');
    final plans = await app.device.plans();
    expect(plans, hasLength(2));
    for (final p in plans) {
      expect([for (final s in p.schedule.latest.slots) s.minutes], [480, 1200]);
      expect('${p.schedule.latest.slots.first.amount}', '2');
    }
    expect(find.textContaining('Ann · Cat'), findsOneWidget);

    await app.tapTip('Give to people: Omega');
    expect(find.text('Already in their plan: Ann, Cat'), findsOneWidget);
    await app.tapText('Save');
    expect(find.text('Choose at least one person'), findsOneWidget);
    await app.tapText('Ben');
    await app.tapText('Save');
    expect(await app.device.plans(), hasLength(3));
  });

  testWidgets('a plan for one person can include others', (tester) async {
    final app = AppHarness(tester);
    final ann = await app.device.member('Ann');
    await app.device.member('Ben');
    await app.device.plan(ann, 'Iron');
    await app.start();
    await app.tapText('Ben');
    await app.tapText('Add medicine');
    await app.tapText('Choose from the bank');
    await app.tapText('Iron');
    expect(find.text('Already in their plan: Ann'), findsOneWidget);
    await app.tapText('Save');
    final plans = await app.device.plans();
    expect(plans, hasLength(2));
    expect({for (final p in plans) p.memberId}, hasLength(2));
  });
}
