import 'dart:typed_data';

import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart';

import 'report_content.dart';

/// The font has no ⅓ and ⅔.
String withoutThirds(String text) => text
    .replaceAllMapped(RegExp('([0-9])([⅓⅔])'), (m) => '${m[1]} ${m[2]}')
    .replaceAll('⅓', '1/3')
    .replaceAll('⅔', '2/3');

/// Lays the report out on A4 pages. The fonts are embedded, because the
/// standard PDF fonts lack Polish letters.
Future<Uint8List> reportPdf(
  ReportContent report, {
  required ByteData regular,
  required ByteData bold,
}) {
  final document = Document(title: report.title);
  final text = TtfFont.new;
  const grey = PdfColors.grey700;
  String short(String s) {
    final plain = withoutThirds(s);
    // One row must fit on a page.
    return plain.length <= 600 ? plain : '${plain.substring(0, 600)}…';
  }

  document.addPage(
    MultiPage(
      maxPages: 500,
      pageFormat: PdfPageFormat.a4,
      margin: const EdgeInsets.all(40),
      theme: ThemeData.withFont(base: text(regular), bold: text(bold)),
      footer: (context) => Padding(
        padding: const EdgeInsets.only(top: 12),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
              child: Text(
                report.footer,
                style: const TextStyle(fontSize: 8, color: grey),
              ),
            ),
            SizedBox(width: 12),
            Text(
              '${context.pageNumber} / ${context.pagesCount}',
              style: const TextStyle(fontSize: 8, color: grey),
            ),
          ],
        ),
      ),
      build: (context) => [
        Text(
          short(report.title),
          style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
        ),
        SizedBox(height: 6),
        for (final fact in report.facts)
          Text(fact, style: const TextStyle(fontSize: 10)),
        for (final table in report.tables) ...[
          SizedBox(height: 18),
          Text(
            table.title,
            style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold),
          ),
          SizedBox(height: 6),
          if (table.rows.isEmpty)
            Text(report.none, style: const TextStyle(fontSize: 9, color: grey))
          else
            TableHelper.fromTextArray(
              headers: table.columns,
              data: [
                for (final row in table.rows) [for (final c in row) short(c)],
              ],
              columnWidths: {
                for (final (i, w) in table.widths.indexed)
                  i: FlexColumnWidth(w),
              },
              cellAlignment: Alignment.topLeft,
              headerAlignment: Alignment.bottomLeft,
              headerStyle: TextStyle(fontSize: 9, fontWeight: FontWeight.bold),
              cellStyle: const TextStyle(fontSize: 9),
              cellPadding: const EdgeInsets.symmetric(
                horizontal: 4,
                vertical: 3,
              ),
              border: const TableBorder(
                horizontalInside: BorderSide(
                  color: PdfColors.grey300,
                  width: 0.5,
                ),
                bottom: BorderSide(color: PdfColors.grey300, width: 0.5),
              ),
            ),
          if (table.note case final note?)
            Padding(
              padding: const EdgeInsets.only(top: 4),
              child: Text(
                note,
                style: const TextStyle(fontSize: 8, color: grey),
              ),
            ),
        ],
      ],
    ),
  );
  return document.save();
}
