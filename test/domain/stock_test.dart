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

  Forecast forecast(
    double left,
    List<Use> uses, [
    DoseUnit unit = DoseUnit.tablet,
  ]) => Forecast.of((amount: left, unit: unit), uses, today);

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
}
