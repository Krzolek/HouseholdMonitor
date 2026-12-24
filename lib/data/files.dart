import 'dart:convert';

import 'package:file_picker/file_picker.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// The system's own file dialogs. Replaced in tests.
class FileDialogs {
  const FileDialogs();

  /// Returns false when the user cancels.
  Future<bool> save(String name, String text) =>
      saveBytes(name, utf8.encode(text), 'application/json');

  /// Returns false when the user cancels.
  Future<bool> saveBytes(String name, Uint8List bytes, String type) async =>
      await FilePicker.saveFile(fileName: name, bytes: bytes, mimeType: type) !=
      null;

  /// Returns null when the user cancels.
  Future<String?> open() async {
    final file = await FilePicker.pickFile();
    if (file == null) return null;
    return utf8.decode(await file.readAsBytes(), allowMalformed: true);
  }

  Future<String?> folder() async =>
      (await FilePicker.pickDirectory())?.toFilePath();

  /// Android and iOS do not let apps write to an ordinary folder path.
  bool get canUseFolder => defaultTargetPlatform == TargetPlatform.windows;
}

final fileDialogsProvider = Provider<FileDialogs>((ref) => const FileDialogs());
