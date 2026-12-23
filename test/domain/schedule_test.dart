import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:household_monitor/domain/amount.dart';
import 'package:household_monitor/domain/day.dart';
import 'package:household_monitor/domain/schedule.dart';

DoseSlot slot(String id, int hour, [Amount amount = Amount.one]) =>
    DoseSlot(id: id, minutes: hour * 60, amount: amount);

void main() {
  final monday = Day(
    2026,
    3,
    23,
  ); // The week before the clocks change in Europe.

  List<String> ids(Schedule s, Day day, {Day? end}) => [
    for (final slot in s.slotsOn(day, end: end)) slot.id,
  ];

  test('days cross months, leap days and clock changes', () {
    expect(Day(2028, 2, 28).addDays(1), Day(2028, 2, 29));
    expect(Day(2026, 12, 31).addDays(1), Day(2027, 1, 1));
    expect(monday.addDays(14).daysSince(monday), 14);
    expect(() => Day.parse('2026-02-30'), throwsFormatException);
  });

  test('daily doses are in time order, within start and end', () {
    final s = Schedule([
      Revision(
        from: monday,
        unit: DoseUnit.tablet,
        slots: [slot('b', 20), slot('a', 8)],
      ),
    ]);
    expect(ids(s, monday), ['a', 'b']);
    expect(ids(s, monday.addDays(-1)), isEmpty);
    expect(ids(s, monday.addDays(3), end: monday.addDays(3)), ['a', 'b']);
    expect(ids(s, monday.addDays(4), end: monday.addDays(3)), isEmpty);
  });

  test('chosen weekdays', () {
    final s = Schedule([
      Revision(
        from: monday,
        unit: DoseUnit.ml,
        recurrence: Recurrence.weekdays,
        weekdays: {1, 4},
        slots: [slot('a', 8)],
      ),
    ]);
    final due = [
      for (var i = 0; i < 7; i++)
        if (ids(s, monday.addDays(i)).isNotEmpty) i,
    ];
    expect(due, [0, 3]);
  });

  test('editing an every-N-days plan keeps its cycle', () {
    Revision revision(Day from, Amount amount) => Revision(
      from: from,
      anchor: monday,
      unit: DoseUnit.tablet,
      recurrence: Recurrence.interval,
      intervalDays: 3,
      slots: [slot('a', 8, amount)],
    );
    final s = Schedule([revision(monday, Amount.one)])
        .revise(revision(monday.addDays(1), Amount(2)));
    final due = [
      for (var i = 0; i < 10; i++)
        if (ids(s, monday.addDays(i)).isNotEmpty) i,
    ];
    expect(due, [0, 3, 6, 9]);
  });

  test('editing does not change earlier days', () {
    Revision revision(Day from, Amount amount) => Revision(
      from: from,
      unit: DoseUnit.tablet,
      slots: [slot('a', 8, amount)],
    );
    final edit = monday.addDays(5);
    var s = Schedule([revision(monday, Amount.one)]);
    s = s.revise(revision(edit, Amount(2)));
    s = s.revise(revision(edit, Amount(3)));
    expect(s.revisions, hasLength(2));
    expect(s.slotsOn(edit.addDays(-1)).single.amount, Amount.one);
    expect(s.slotsOn(edit).single.amount, Amount(3));
  });

  test('on-demand plans are never due', () {
    final s = Schedule([
      Revision(from: monday, unit: DoseUnit.ml, onDemand: true),
    ]);
    expect(ids(s, monday), isEmpty);
  });

  test('survives storage', () {
    final s = Schedule([
      Revision(
        from: monday,
        anchor: monday.addDays(-2),
        unit: DoseUnit.teaspoon,
        recurrence: Recurrence.interval,
        intervalDays: 2,
        weekdays: {7, 1},
        slots: [slot('a', 8, Amount(1, 2))],
        onDemandAmount: Amount(5),
        minGapMinutes: 360,
        maxPerDay: 4,
        instructions: 'with food',
      ),
    ]);
    final text = jsonEncode(s.toJson());
    expect(
      jsonEncode(Schedule.fromJson(jsonDecode(text) as List).toJson()),
      text,
    );
  });
}
