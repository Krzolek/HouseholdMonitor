import 'package:flutter_test/flutter_test.dart';
import 'package:household_monitor/features/reminders/upcoming.dart';

import '../../data/fixtures.dart';

void main() {
  test('groups by time and leaves out past, recorded and on-demand', () async {
    final d = TestDevice('phone', now: DateTime(2026, 1, 10, 12));
    addTearDown(d.db.close);
    final ann = await d.member('Ann');
    final bob = await d.member('Bob');
    final iron = await d.plan(ann, 'Iron', hours: [8, 20, 21]);
    await d.plan(bob, 'Zinc', hours: [20]);
    await d.plan(bob, 'Syrup', onDemand: true);
    await d.take(iron, slotId: 'slot21');
    final found = upcomingReminders(
      d.now,
      await d.plans(),
      await d.logsToday(),
      days: 2,
    );
    expect(
      [for (final r in found) (r.at.day, r.at.hour, r.doses.length)],
      [(10, 20, 2), (11, 8, 1), (11, 20, 2), (11, 21, 1)],
    );
    expect(
      upcomingReminders(d.now, await d.plans(), const [], limit: 3),
      hasLength(3),
    );
  });
}
