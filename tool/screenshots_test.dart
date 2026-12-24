// Renders the main screens with fictional data into build/screenshots:
//   flutter test tool/screenshots_test.dart
import 'dart:io';
import 'dart:ui' as ui;

import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:household_monitor/data/settings.dart';
import 'package:household_monitor/domain/body.dart';
import 'package:household_monitor/domain/day.dart';
import 'package:household_monitor/domain/schedule.dart';

import 'package:household_monitor/features/measurements/measurement_chart.dart';
import 'package:household_monitor/features/report/report_content.dart';
import 'package:household_monitor/features/report/report_pdf.dart';
import 'package:household_monitor/features/report/report_screen.dart';

import '../test/features/harness.dart';

Future<void> _loadFonts() async {
  final sdk = File(Platform.resolvedExecutable).parent.path;
  final root = sdk.substring(0, sdk.replaceAll(r'\', '/').indexOf('/cache/'));
  final fonts = '$root/cache/artifacts/material_fonts';
  for (final (family, files) in [
    ('Roboto', ['Roboto-Regular.ttf', 'Roboto-Medium.ttf']),
    ('Segoe UI', ['Roboto-Regular.ttf', 'Roboto-Medium.ttf']),
    ('MaterialIcons', ['MaterialIcons-Regular.otf']),
  ]) {
    final loader = FontLoader(family);
    for (final file in files) {
      loader.addFont(
        File('$fonts/$file').readAsBytes().then(ByteData.sublistView),
      );
    }
    await loader.load();
  }
}

void main() {
  setUpAll(_loadFonts);

  for (final (language, theme, size) in [
    ('en', AppTheme.light, const Size(400, 850)),
    ('pl', AppTheme.dark, const Size(400, 850)),
    ('pl', AppTheme.light, const Size(1100, 750)),
  ]) {
    testWidgets('$language ${size.width.toInt()}', (tester) async {
      final app = AppHarness(tester);
      final device = app.device;
      final pl = language == 'pl';
      Future<void> shot(String name) async {
        final boundary = tester.renderObject<RenderRepaintBoundary>(
          find.byKey(AppHarness.screen),
        );
        await tester.runAsync(() async {
          final image = await boundary.toImage(pixelRatio: 1.5);
          final data = await image.toByteData(format: ui.ImageByteFormat.png);
          final file = File(
            'build/screenshots/${language}_${size.width.toInt()}_$name.png',
          );
          file.createSync(recursive: true);
          file.writeAsBytesSync(data!.buffer.asUint8List());
        });
      }

      final ann = await device.member(
        pl ? 'Ania' : 'Ann',
        birth: Day(1988, 5, 2),
        sex: Sex.female,
      );
      final ben = await device.member('Ben', birth: Day(2020, 3, 9));
      final now = device.now;
      device.now = DateTime(now.year, now.month, now.day, 7, 40);
      final vitamin = await device.plan(ann, pl ? 'Witamina D' : 'Vitamin D');
      await device.plan(ann, pl ? 'Żelazo' : 'Iron', hours: [8, 20]);
      await device.plan(ann, 'Magnez', hours: [20]);
      final syrup = await device.plan(
        ben,
        pl ? 'Syrop na gorączkę' : 'Fever syrup',
        onDemand: true,
        minGapMinutes: 360,
        maxPerDay: 4,
      );
      await device.plan(ben, 'Omega 3', hours: [13]);
      await device.count(vitamin, 9);
      await device.count(syrup, 80, DoseUnit.ml);
      await device.take(vitamin, slotId: 'slot8');
      device.now = DateTime(now.year, now.month, now.day, 9, 50);
      await device.take(syrup);
      device.now = now;
      await device.repo.saveMember(
        id: ann.id,
        name: ann.name,
        birthDate: ann.birthDate,
        sex: ann.sex,
        color: 1,
        tracked: {
          MeasurementType.weight,
          MeasurementType.height,
          MeasurementType.waist,
          MeasurementType.hip,
        },
      );
      await device.repo.saveMeasurements(ann.id, {
        MeasurementType.weight: 64.2,
        MeasurementType.height: 169,
        MeasurementType.waist: 74,
        MeasurementType.hip: 98,
      }, now.subtract(const Duration(days: 3)));

      for (final (days, weight, waist) in [
        (320, 68.4, 80.0),
        (250, 67.9, 79.0),
        (190, 66.1, 77.5),
        (120, 66.6, 77.0),
        (60, 65.0, 75.5),
      ]) {
        await device.repo.saveMeasurements(ann.id, {
          MeasurementType.weight: weight,
          MeasurementType.waist: waist,
        }, now.subtract(Duration(days: days)));
      }
      await device.addBox(vitamin, 60, expires: Day(2027, 5, 31));
      await device.addBox(vitamin, 4, expires: Day(2025, 12, 31));
      final data = await device.repo.reportData(
        ann.id,
        Day(2025, 1, 10),
        device.today,
      );

      await app.start(
        settings: DeviceSettings(
          language: language,
          theme: theme,
          giverName: pl ? 'Tata' : 'Dad',
        ),
        size: size,
      );
      Future<void> back() async {
        tester.state<NavigatorState>(find.byType(Navigator).first).pop();
        await tester.pumpAndSettle();
      }

      await shot('today');
      await app.tapText(pl ? 'Podaj' : 'Give');
      await shot('dose');
      await app.tapText(pl ? 'Kto podał' : 'Given by');
      await shot('giver');
      await back();
      await back();
      await app.tapTip(pl ? 'Pomiary' : 'Measurements');
      await shot('measurements');
      await app.scrollTo(pl ? 'W czasie' : 'Over time');
      if (!pl) await app.tapText('BMI');
      await Scrollable.ensureVisible(
        tester.element(find.byType(LineChart)),
        alignment: 0.6,
      );
      await tester.pumpAndSettle();
      await shot('chart');
      await back();
      await app.tapTip(pl ? 'Więcej' : 'More');
      await app.tapText(pl ? 'Osoby' : 'People');
      await app.tapText(ann.name);
      await shot('person');
      await app.tapTip(pl ? 'Raport dla lekarza' : 'Report for a doctor');
      await shot('report');
      final content = ReportContent.of(
        tester.element(find.byType(ReportScreen)),
        member: ann,
        plans: data.plans,
        logs: data.logs,
        medicines: data.medicines,
        measurements: data.measurements,
        from: Day(2025, 1, 10),
        to: device.today,
        now: now,
      );
      await tester.runAsync(() async {
        final [regular, bold] = [
          for (final weight in ['Regular', 'Bold'])
            ByteData.sublistView(
              File('assets/fonts/Roboto-$weight.ttf').readAsBytesSync(),
            ),
        ];
        File('build/screenshots/$language.pdf').writeAsBytesSync(
          await reportPdf(content, regular: regular, bold: bold),
        );
      });
      await back();
      await app.tapText(pl ? 'Żelazo' : 'Iron');
      await shot('plan');
      await back();
      await back();
      await back();
      await app.tapTip(pl ? 'Więcej' : 'More');
      await app.tapText(pl ? 'Ustawienia' : 'Settings');
      await shot('settings');
      await back();
      await app.tapTip(pl ? 'Apteczka' : 'Medicine bank');
      await shot('bank');
      await app.tapText(pl ? 'Witamina D' : 'Vitamin D');
      await app.scrollTo(pl ? 'Dodaj opakowanie' : 'Add a package');
      await shot('stock');
      await back();
      await app.tapTip(
        pl ? 'Przypisz osobom: Omega 3' : 'Give to people: Omega 3',
      );
      await shot('link');
      await back();
      await app.tapText(pl ? 'Dodaj' : 'Add');
      await app.type(pl ? 'Nazwa leku' : 'Medicine name', 'ibu');
      await shot('hints');
    });
  }
}
