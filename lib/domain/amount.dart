/// An exact positive quantity such as 1/2 or 5.
class Amount {
  factory Amount(int numerator, [int denominator = 1]) {
    if (numerator <= 0 || denominator <= 0) {
      throw const FormatException('An amount must be positive');
    }
    final divisor = numerator.gcd(denominator);
    return Amount._(numerator ~/ divisor, denominator ~/ divisor);
  }

  const Amount._(this.numerator, this.denominator);

  /// Accepts `2`, `0.5`, `0,5`, `1/2`, `1 1/2`, `½` and `1½`.
  factory Amount.parse(String input) =>
      tryParse(input) ?? (throw FormatException('Not an amount', input));

  static const one = Amount._(1, 1);

  static const _glyphs = {
    '½': (1, 2),
    '¼': (1, 4),
    '¾': (3, 4),
    '⅓': (1, 3),
    '⅔': (2, 3),
  };

  final int numerator;
  final int denominator;

  static Amount? tryParse(String input) {
    var text = input.trim();
    for (final MapEntry(key: glyph, value: (n, d)) in _glyphs.entries) {
      text = text.replaceAll(glyph, ' $n/$d');
    }
    text = text.trim();
    final fraction = RegExp(r'^(?:(\d{1,6})\s+)?(\d{1,6})\s*/\s*(\d{1,6})$')
        .firstMatch(text);
    if (fraction != null) {
      final whole = int.parse(fraction[1] ?? '0');
      final d = int.parse(fraction[3]!);
      final n = whole * d + int.parse(fraction[2]!);
      return n > 0 && d > 0 ? Amount(n, d) : null;
    }
    final decimal = RegExp(r'^(\d{1,6})(?:[.,](\d{1,4}))?$').firstMatch(text);
    if (decimal == null) return null;
    final places = decimal[2] ?? '';
    final n = int.parse('${decimal[1]}$places');
    return n > 0 ? Amount(n, _powerOfTen(places.length)) : null;
  }

  double get value => numerator / denominator;

  /// Text for people: `½`, `1½`, `2.5`, `3/7`.
  String format({String decimalSeparator = '.'}) {
    if (denominator == 1) return '$numerator';
    final whole = numerator ~/ denominator;
    final rest = (numerator % denominator, denominator);
    for (final MapEntry(key: glyph, value: parts) in _glyphs.entries) {
      if (parts == rest) return whole == 0 ? glyph : '$whole$glyph';
    }
    for (var places = 1; places <= 4; places++) {
      final scale = _powerOfTen(places);
      if (scale % denominator == 0) {
        final digits = '${numerator * (scale ~/ denominator)}'.padLeft(
          places + 1,
          '0',
        );
        final split = digits.length - places;
        return '${digits.substring(0, split)}$decimalSeparator'
            '${digits.substring(split)}';
      }
    }
    return toString();
  }

  static int _powerOfTen(int exponent) => int.parse('1${'0' * exponent}');

  @override
  bool operator ==(Object other) =>
      other is Amount &&
      other.numerator == numerator &&
      other.denominator == denominator;

  @override
  int get hashCode => Object.hash(numerator, denominator);

  /// Text for storage: `1/2` or `2`.
  @override
  String toString() =>
      denominator == 1 ? '$numerator' : '$numerator/$denominator';
}
