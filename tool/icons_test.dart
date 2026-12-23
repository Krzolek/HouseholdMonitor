// Redraws every app icon after a design change:
//   flutter test tool/icons_test.dart
import 'dart:io';
import 'dart:typed_data';
import 'dart:ui';

import 'package:flutter_test/flutter_test.dart';

Future<Uint8List> _draw(int size, {required bool square}) async {
  final recorder = PictureRecorder();
  final canvas = Canvas(recorder)..scale(size / 100);
  canvas.drawRRect(
    RRect.fromLTRBR(0, 0, 100, 100, Radius.circular(square ? 0 : 22)),
    Paint()..color = const Color(0xFF00696D),
  );
  final house = Path()
    ..moveTo(50, 18)
    ..lineTo(84, 48)
    ..lineTo(75, 48)
    ..lineTo(75, 80)
    ..lineTo(25, 80)
    ..lineTo(25, 48)
    ..lineTo(16, 48)
    ..close();
  canvas.drawPath(house, Paint()..color = const Color(0xFFFFFFFF));
  final cross = Paint()..color = const Color(0xFF00696D);
  canvas.drawRect(const Rect.fromLTRB(45, 43, 55, 73), cross);
  canvas.drawRect(const Rect.fromLTRB(35, 53, 65, 63), cross);
  final image = await recorder.endRecording().toImage(size, size);
  final data = await image.toByteData(format: ImageByteFormat.png);
  return data!.buffer.asUint8List();
}

/// A Windows icon that holds PNG images.
Uint8List _ico(Map<int, Uint8List> images) {
  final header = ByteData(6 + 16 * images.length)
    ..setUint16(2, 1, Endian.little)
    ..setUint16(4, images.length, Endian.little);
  var offset = header.lengthInBytes;
  for (final (i, MapEntry(key: size, value: png)) in images.entries.indexed) {
    final at = 6 + 16 * i;
    header
      ..setUint8(at, size % 256)
      ..setUint8(at + 1, size % 256)
      ..setUint16(at + 4, 1, Endian.little)
      ..setUint16(at + 6, 32, Endian.little)
      ..setUint32(at + 8, png.length, Endian.little)
      ..setUint32(at + 12, offset, Endian.little);
    offset += png.length;
  }
  return Uint8List.fromList([
    ...header.buffer.asUint8List(),
    for (final png in images.values) ...png,
  ]);
}

void main() {
  test('draw icons', () async {
    final android = Directory('android/app/src/main/res');
    final ios = Directory('ios/Runner/Assets.xcassets/AppIcon.appiconset');
    for (final (folder, square) in [(android, false), (ios, true)]) {
      for (final file in folder.listSync(recursive: true).whereType<File>()) {
        final name = file.uri.pathSegments.last;
        if (name != 'ic_launcher.png' && !name.startsWith('Icon-App')) continue;
        final width = ByteData.sublistView(file.readAsBytesSync())
            .getUint32(16);
        file.writeAsBytesSync(await _draw(width, square: square));
      }
    }
    File('windows/runner/resources/app_icon.ico').writeAsBytesSync(
      _ico({
        for (final s in [16, 32, 48, 256]) s: await _draw(s, square: false),
      }),
    );
  });
}
