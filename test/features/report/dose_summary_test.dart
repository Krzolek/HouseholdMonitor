import 'package:flutter_test/flutter_test.dart';
import 'package:household_monitor/domain/amount.dart';
import 'package:household_monitor/domain/day.dart';
import 'package:household_monitor/domain/schedule.dart';
import 'package:household_monitor/features/report/dose_summary.dart';

import '../../data/fixtures.dart';

void main() {
  test('counts taken, skipped, missed, and nothing still to come', () async {
    final d = TestDevice('phone', now: DateTime(2026, 1, 1, 7));
    addTearDown(d.db.close);
    final ann = await d.member('Ann');
    final iron = await d.plan(ann, 'Iron', hours: [8, 20]);
    final syrup = await d.plan(ann, 'Syrup', onDemand: true);
    final gone = await d.plan(ann, 'Zinc');
    d.now = DateTime(2026, 1, 1, 9);
    await d.take(iron, slotId: 'slot8');
    await d.take(gone, slotId: 'slot8');
    d.now = DateTime(2026, 1, 2, 9);
    await d.take(iron, slotId: 'slot8', status: DoseStatus.skipped);
    await d.take(syrup);
    await d.repo.recordDose(
      plan: iron,
      slotId: 'slot20',
      day: Day(2026, 1, 2),
      status: DoseStatus.taken,
      amount: Amount(2),
      unit: DoseUnit.tablet,
      moment: DateTime(2026, 1, 2, 20),
    );
    await d.repo.deletePlan(gone.id);
    // Also recorded by another device before they synced.
    final twice = await d.take(iron);
    await d.db.customStatement(
      "UPDATE dose_logs SET slot_id = 'slot20' WHERE id = ?",
      [twice],
    );

    d.now = DateTime(2026, 1, 3, 12);
    final from = Day(2026, 1, 1);
    final data = await d.repo.reportData(ann.id, from, d.today);
    final summary = DoseSummary.of(
      data.plans,
      data.logs,
      from: from,
      to: d.today,
      now: d.now,
    );
    // 1 January: 8 and 20. 2 January: both. 3 January: only 8 so far.
    final count = summary.regular[iron.medicineId]!;
    expect(
      (count.planned, count.taken, count.skipped, count.notRecorded),
      (5, 2, 1, 2),
    );
    expect(summary.regular[gone.medicineId]!.taken, 1);
    expect(summary.onDemand, hasLength(1));
    expect(
      [for (final e in summary.exceptions) (e.log.status, e.planned)],
      [(DoseStatus.skipped, null), (DoseStatus.taken, Amount.one)],
    );

    final later = await d.repo.reportData(ann.id, Day(2026, 1, 2), d.today);
    expect(later.logs.every((l) => l.day == Day(2026, 1, 2)), isTrue);
  });
}
