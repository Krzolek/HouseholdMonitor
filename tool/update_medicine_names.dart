// Rebuilds assets/medicine_names.txt from Poland's official register of
// medicines. Get the CSV from https://dane.gov.pl/pl/dataset/397, then run:
//   dart run tool/update_medicine_names.dart <file.csv> <date of the file>
import 'dart:convert';
import 'dart:io';

/// Splits `"a";"b ""c"""` into fields. Fields may contain line breaks.
Iterable<List<String>> readCsv(String text) sync* {
  final field = RegExp('"((?:[^"]|"")*)"(;|\r?\n|\$)');
  var row = <String>[];
  for (final match in field.allMatches(text)) {
    row.add(match[1]!.replaceAll('""', '"'));
    if (match[2] != ';') {
      yield row;
      row = [];
    }
  }
}

void main(List<String> args) {
  final rows = readCsv(
    utf8.decode(File(args[0]).readAsBytesSync()).replaceFirst('\uFEFF', ''),
  ).toList();
  final header = rows.removeAt(0);
  final name = header.indexOf('Nazwa Produktu Leczniczego');
  final substance = header.indexOf('Nazwa powszechnie stosowana');
  final kind = header.indexOf('Rodzaj preparatu');
  final packs = header.indexOf('Opakowanie');

  // Medicines for people that a pharmacy can sell. The other categories are
  // only for hospitals.
  final sold = RegExp('¦ (OTC|Rp|Rpz|Rpw) ¦');
  final names = <String, String>{};
  final sharedWords = <String, Set<String>>{};
  for (final row in rows) {
    if (row.length != header.length) throw FormatException('Bad row: $row');
    if (row[kind] != 'Ludzki' || !sold.hasMatch(row[packs])) continue;
    final text = row[name].replaceAll(RegExp(r'\s+'), ' ').trim();
    if (text.length < 2) continue;
    names.putIfAbsent(text.toLowerCase(), () => text);
    // "Ibuprofen Hasco" and others also give plain "Ibuprofen".
    final word = text.split(' ').first;
    if (word.length >= 6 &&
        row[substance].toLowerCase().startsWith(
          word.toLowerCase().substring(0, 6),
        )) {
      sharedWords.putIfAbsent(word, () => {}).add(text.toLowerCase());
    }
  }
  for (final MapEntry(key: word, value: uses) in sharedWords.entries) {
    if (uses.length >= 3) names.putIfAbsent(word.toLowerCase(), () => word);
  }
  final keys = names.keys.toList()..sort();
  File('assets/medicine_names.txt').writeAsStringSync(
    [
      '# Medicine names selected from "Rejestr Produktów Leczniczych" by '
          'Centrum e-Zdrowia, https://dane.gov.pl/pl/dataset/397, data of '
          '${args[1]}, licence CC BY 4.0 '
          '(https://creativecommons.org/licenses/by/4.0/). Changed: only '
          'names, without duplicates, veterinary and hospital-only products.',
      for (final key in keys) names[key]!,
      '',
    ].join('\n'),
  );
  stdout.writeln('${keys.length} names');
}
