import 'package:flutter_test/flutter_test.dart';
import 'package:household_monitor/domain/amount.dart';

void main() {
  test('reads the ways people write amounts', () {
    final half = Amount(1, 2);
    for (final text in ['1/2', '0.5', '0,5', '½', ' 2/4 ', '0.50']) {
      expect(Amount.parse(text), half, reason: text);
    }
    for (final text in ['1 1/2', '1½', '1 ½', '1,5', '3/2']) {
      expect(Amount.parse(text), Amount(3, 2), reason: text);
    }
    expect(Amount.parse('5'), Amount(5));
  });

  test('rejects what is not a positive amount', () {
    for (final text in [
      '',
      '0',
      '0/2',
      '1/0',
      '-1',
      'a',
      '1.2.3',
      '½½',
      '.5',
    ]) {
      expect(Amount.tryParse(text), isNull, reason: text);
    }
  });

  test('formats for people', () {
    expect(Amount(1, 2).format(), '½');
    expect(Amount(3, 2).format(), '1½');
    expect(Amount(5, 3).format(), '1⅔');
    expect(Amount(1, 20).format(), '0.05');
    expect(Amount(125, 10).format(decimalSeparator: ','), '12½');
    expect(Amount(24, 10).format(decimalSeparator: ','), '2,4');
    expect(Amount(3, 7).format(), '3/7');
  });

  test('survives storage and what is shown can be typed back', () {
    for (final a in [Amount(1, 3), Amount(7), Amount(7, 4), Amount(1, 8)]) {
      expect(Amount.parse('$a'), a);
      expect(Amount.parse(a.format()), a);
    }
  });
}
