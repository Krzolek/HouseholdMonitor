import 'package:flutter_test/flutter_test.dart';
import 'package:household_monitor/domain/amount.dart';
import 'package:household_monitor/domain/day.dart';
import 'package:household_monitor/domain/schedule.dart';
import 'package:household_monitor/domain/stock.dart';

void main() {
  final today = Day(2026, 1, 10);

  Schedule plan({
    int perDay = 1,
    DoseUnit unit = DoseUnit.tablet,
    Amount amount = Amount.one,
    bool onDemand = false,
    int everyDays = 1,
  }) => Schedule([
    Revision(
      from: today,
      unit: unit,
      onDemand: onDemand,
      onDemandAmount: amount,
      recurrence: everyDays == 1 ? Recurrence.daily : Recurrence.interval,
      intervalDays: everyDays,
      slots: [
        for (var i = 0; i < perDay; i++)
          DoseSlot(id: 's$i', minutes: 480 + i, amount: amount),
      ],
    ),
  ]);

  Box box(
    double? amount, {
    String id = 'a',
    DoseUnit unit = DoseUnit.tablet,
    Day? expires,
  }) => Box(
    id: id,
    amount: amount,
    unit: unit,
    expires: expires,
    countedAt: today.at(0),
  );

  Forecast forecast(
    double left,
    List<Use> uses, [
    DoseUnit unit = DoseUnit.tablet,
  ]) => Forecast.of([box(left, unit: unit)], uses, today);

  test('units convert only within volumes or masses', () {
    expect(convertUnit(2, DoseUnit.teaspoon, DoseUnit.ml), 10);
    expect(convertUnit(500, DoseUnit.mcg, DoseUnit.mg), 0.5);
    expect(convertUnit(1, DoseUnit.tablet, DoseUnit.tablet), 1);
    expect(convertUnit(1, DoseUnit.tablet, DoseUnit.mg), isNull);
    expect(convertUnit(1, DoseUnit.ml, DoseUnit.mg), isNull);
  });

  test('stock may be zero, unlike a dose', () {
    expect(parseStock('0'), 0);
    expect(parseStock('0,0'), 0);
    expect(parseStock('2 1/2'), 2.5);
    expect(parseStock(''), isNull);
    expect(parseStock('-1'), isNull);
  });

  test('everyone who takes it counts', () {
    final uses = [Use(plan(perDay: 2)), Use(plan())];
    // Three a day: 9 cover three days, so the fourth is short.
    expect(forecast(9, uses).runsOut, today.addDays(3));
    expect(forecast(0, uses).runsOut, today);
    expect(forecast(1000, uses).runsOut, isNull);
  });

  test('doses already recorded today are not needed again', () {
    final use = Use(plan(), recordedToday: {'s0'});
    expect(forecast(1, [use]).runsOut, today.addDays(2));
  });

  test('follows the cycle, the end date and the unit', () {
    expect(forecast(2, [Use(plan(everyDays: 3))]).runsOut, today.addDays(6));
    expect(forecast(2, [Use(plan(), end: today.addDays(1))]).runsOut, isNull);
    final spoon = Use(plan(unit: DoseUnit.teaspoon));
    expect(forecast(12, [spoon], DoseUnit.ml).runsOut, today.addDays(2));
    expect(
      forecast(1, [Use(plan(perDay: 3, amount: Amount(1, 3)))]).runsOut,
      today.addDays(1),
    );
  });

  test('a unit that cannot be compared is pointed out', () {
    final found = forecast(5, [Use(plan(unit: DoseUnit.iu))]);
    expect(found.uncounted, isTrue);
    expect(found.runsOut, isNull);
  });

  test('when needed: warns below three doses', () {
    final use = Use(plan(onDemand: true, amount: Amount(2)));
    expect(forecast(6, [use]).fewLeft, isFalse);
    expect(forecast(5, [use]).fewLeft, isTrue);
    expect(forecast(0, const []).fewLeft, isFalse);
  });

  test('what expires before it is used does not count', () {
    final boxes = [
      box(10, expires: today.addDays(2)),
      box(5, id: 'b', expires: today.addDays(90)),
    ];
    // Three days from the first box, then five from the second.
    expect(Forecast.of(boxes, [Use(plan())], today).runsOut, today.addDays(8));
    final expired = [box(10, expires: today.addDays(-1))];
    expect(Forecast.of(expired, [Use(plan())], today).runsOut, today);
  });

  group('taking from boxes', () {
    Taken dose(double amount, {int day = 0, DoseUnit unit = DoseUnit.tablet}) =>
        (moment: today.addDays(day).at(480), amount: amount, unit: unit);
    List<double?> left(List<Box> boxes, List<Taken> doses) => [
      for (final b in leftIn(boxes, doses)) b.amount,
    ];

    test('one dose can finish a box and start the next', () {
      expect(
        left([box(5, id: 'b'), box(1, expires: today.addDays(9))], [dose(2)]),
        [0, 4],
      );
    });

    test('an expired box is used only when there is no other', () {
      final boxes = [box(5, expires: today), box(2, id: 'b')];
      expect(left(boxes, [dose(1), dose(1, day: 1)]), [4, 1]);
      expect(left(boxes, [dose(3, day: 1)]), [4, 0]);
    });

    test('boxes without a count, or added later, are left alone', () {
      final late = Box(
        id: 'z',
        amount: 9,
        unit: DoseUnit.tablet,
        countedAt: today.addDays(1).at(0),
      );
      final dated = box(null, id: 'c', expires: today.addDays(1));
      expect(left([dated, late, box(3)], [dose(1)]), [null, 2, 9]);
      expect(totalOf([dated]), isNull);
    });

    test('thirds add up and units convert', () {
      expect(left([box(1)], [for (var i = 0; i < 3; i++) dose(1 / 3)]), [0]);
      expect(
        left(
          [
            box(4, unit: DoseUnit.ml, expires: today.addDays(5)),
            box(100, id: 'b', unit: DoseUnit.ml),
          ],
          [dose(1, unit: DoseUnit.teaspoon)],
        ),
        [0, 99],
      );
    });
  });
}
