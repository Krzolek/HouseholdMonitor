// Fails when a resolved package has no licence file or one that is not on the
// permissive list below.
import 'dart:convert';
import 'dart:io';

final _permissive = {
  'MIT': RegExp('Permission is hereby granted, free of charge'),
  'BSD': RegExp('Redistribution and use in source and binary forms'),
  'Apache-2.0': RegExp(r'Apache License\s+Version 2\.0'),
  'MPL-2.0': RegExp('Mozilla Public License,? [Vv]ersion 2.0'),
  'ISC': RegExp('Permission to use, copy, modify, and/or distribute'),
  'Unlicense': RegExp('released into the public domain'),
};
final _copyleft = RegExp(
  r'GNU (AFFERO |LESSER |LIBRARY )?GENERAL PUBLIC LICENSE',
  caseSensitive: false,
);

void main() {
  final config = File('.dart_tool/package_config.json');
  final json = jsonDecode(config.readAsStringSync()) as Map<String, dynamic>;
  final failures = <String>[];
  final counts = <String, int>{};
  for (final p in (json['packages'] as List).cast<Map<String, dynamic>>()) {
    final name = p['name'] as String;
    if (name == 'household_monitor') continue;
    var root = p['rootUri'] as String;
    if (!root.endsWith('/')) root += '/';
    final dir = Directory.fromUri(config.absolute.uri.resolve(root));
    final files = dir.listSync().whereType<File>().where(
      (f) => RegExp(
        r'^(licen[sc]e|copying)',
        caseSensitive: false,
      ).hasMatch(f.uri.pathSegments.last),
    );
    // Packages inside the Flutter SDK are covered by the SDK's own licence.
    if (files.isEmpty && dir.path.replaceAll(r'\', '/').contains('/flutter/')) {
      counts['Flutter SDK'] = (counts['Flutter SDK'] ?? 0) + 1;
      continue;
    }
    final text = files.map((f) => f.readAsStringSync()).join('\n');
    final kinds = [
      for (final e in _permissive.entries)
        if (e.value.hasMatch(text)) e.key,
    ];
    if (kinds.isEmpty ||
        (_copyleft.hasMatch(text) && !kinds.contains('MPL-2.0'))) {
      failures.add(
        '$name: ${text.isEmpty ? 'no licence file' : 'not on the permissive list'}',
      );
    } else {
      final key = kinds.join('+');
      counts[key] = (counts[key] ?? 0) + 1;
    }
  }
  stdout.writeln('Licences: $counts');
  if (failures.isNotEmpty) {
    stderr.writeln('Not allowed:\n  ${failures.join('\n  ')}');
    exitCode = 1;
  }
}
