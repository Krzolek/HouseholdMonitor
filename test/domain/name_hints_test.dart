import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:household_monitor/domain/name_hints.dart';
import 'package:household_monitor/domain/schedule.dart';

void main() {
  List<String> match(List<String> names, String query) => [
    for (final h in matchNames([
      for (final n in names) NameHint(n, MedicineKind.medicine),
    ], query))
      h.name,
  ];

  test('starts first, then later words, shortest first', () {
    expect(
      match(['Baby Ibum', 'Ibuprofen', 'Ibum Forte', 'Ibum', 'Tibu'], 'ibu'),
      ['Ibum', 'Ibuprofen', 'Ibum Forte', 'Baby Ibum'],
    );
  });

  test('accents do not matter, one letter is too little', () {
    expect(match(['Żelazo'], 'zel'), ['Żelazo']);
    expect(match(['Żelazo'], 'ŻEL'), ['Żelazo']);
    expect(match(['Żelazo'], 'z'), isEmpty);
    expect(match(['Żelazo'], 'żelazo'), isEmpty);
  });

  test('the shipped list names its source and finds common medicines', () {
    final lines = File('assets/medicine_names.txt').readAsLinesSync();
    expect(lines.first, contains('CC BY 4.0'));
    final names = lines.skip(1).where((l) => l.isNotEmpty).toList();
    expect(names.length, greaterThan(5000));
    expect(match(names, 'Ibuprof'), contains('Ibuprofen'));
    expect(match(names, 'Parace'), contains('Paracetamol'));
  });
}
