import 'dart:io';
import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:household_monitor/features/report/report_content.dart';
import 'package:household_monitor/features/report/report_pdf.dart';
import 'package:pdf/pdf.dart';

void main() {
  final regular = File('assets/fonts/Roboto-Regular.ttf').readAsBytesSync();
  final bold = File('assets/fonts/Roboto-Bold.ttf').readAsBytesSync();

  test('the fonts have every letter and fraction the app writes', () {
    for (final font in [regular, bold]) {
      final glyphs = TtfParser(ByteData.sublistView(font)).charToGlyphIndexMap;
      const text = 'ĄĆĘŁŃÓŚŹŻąćęłńóśźż½¼¾×µ°·–…';
      for (final rune in text.runes) {
        expect(glyphs, contains(rune), reason: String.fromCharCode(rune));
      }
    }
  });

  test('thirds, which the fonts lack, are written out', () {
    expect(withoutThirds('⅓ ml, 1⅔ g, ½'), '1/3 ml, 1 2/3 g, ½');
  });

  test('long tables, long notes and unknown signs are no problem', () async {
    final pdf = await reportPdf(
      ReportContent(
        title: 'Zażółć gęślą jaźń 🐈',
        facts: const ['½ tabletki'],
        none: 'Brak',
        footer: 'x',
        tables: [
          const ReportTable('Pusta', ['A'], [], widths: [1]),
          ReportTable(
            'Długa',
            const ['A', 'B'],
            [
              for (var i = 0; i < 1200; i++) ['$i', 'wpis'],
              ['x', 'bardzo długa notatka ' * 500],
            ],
            widths: const [1, 3],
          ),
        ],
      ),
      regular: ByteData.sublistView(regular),
      bold: ByteData.sublistView(bold),
    );
    expect(String.fromCharCodes(pdf.take(5)), '%PDF-');
  });
}
