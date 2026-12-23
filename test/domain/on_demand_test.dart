import 'package:flutter_test/flutter_test.dart';
import 'package:household_monitor/domain/on_demand.dart';

void main() {
  DateTime at(int hour, [int minute = 0]) =>
      DateTime(2026, 1, 10, hour, minute);

  test('no limits means no warning', () {
    expect(OnDemandCheck.at(at(12), [at(11, 59)]).ok, isTrue);
  });

  test('warns until the minimum gap has passed', () {
    final early = OnDemandCheck.at(at(13), [at(8)], minGapMinutes: 360);
    expect(early.tooSoonUntil, at(14));
    expect(OnDemandCheck.at(at(14), [at(8)], minGapMinutes: 360).ok, isTrue);
  });

  test('warns when filling in a dose shortly before a recorded one', () {
    expect(OnDemandCheck.at(at(6), [at(8)], minGapMinutes: 360).ok, isFalse);
  });

  test('counts doses over a rolling 24 hours, not a calendar day', () {
    final taken = [at(-4), at(2), at(8)]; // 20:00 yesterday, 02:00, 08:00
    final check = OnDemandCheck.at(at(14), taken, maxPerDay: 3);
    expect(check.limitReachedUntil, at(20));
    expect(OnDemandCheck.at(at(20), taken, maxPerDay: 3).ok, isTrue);
    expect(OnDemandCheck.at(at(14), taken, maxPerDay: 4).ok, isTrue);
  });
}
