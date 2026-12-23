import 'dart:async';
import 'dart:io';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../providers.dart';
import 'snapshot.dart';

/// A place that several devices can reach. Google Drive will be another one.
abstract interface class SyncStore {
  Future<List<String>> list();
  Future<String> read(String name);
  Future<void> write(String name, String text);
}

class FolderStore implements SyncStore {
  FolderStore(String path) : _folder = Directory(path);

  final Directory _folder;

  File _file(String name) =>
      File('${_folder.path}${Platform.pathSeparator}$name');

  @override
  Future<List<String>> list() async => [
    await for (final entry in _folder.list())
      if (entry is File) entry.uri.pathSegments.last,
  ];

  @override
  Future<String> read(String name) => _file(name).readAsString();

  /// Replaces the file in one step, so other devices never see half of it.
  @override
  Future<void> write(String name, String text) async {
    final temporary = _file('$name.tmp');
    await temporary.writeAsString(text, flush: true);
    await temporary.rename(_file(name).path);
  }
}

class Synchronizer {
  Synchronizer(this.codec, this.store, this.deviceId);

  static final _name = RegExp(r'^household-[0-9a-zA-Z-]+\.json$');

  final SnapshotCodec codec;
  final SyncStore store;
  final String deviceId;
  final _merged = <String, String>{};
  String? _written;

  String get ownFile => 'household-$deviceId.json';

  /// Merges the other devices' files, then updates this device's own file.
  /// Returns the names of files that could not be read.
  Future<List<String>> run() async {
    final unreadable = <String>[];
    final names = await store.list();
    for (final name in names) {
      if (name == ownFile || !_name.hasMatch(name)) continue;
      try {
        final text = await store.read(name);
        if (_merged[name] == text) continue;
        await codec.merge(text);
        _merged[name] = text;
      } on SnapshotException {
        // Perhaps still being copied, or from a newer app. Tried again later.
        unreadable.add(name);
      } on FileSystemException {
        unreadable.add(name);
      }
    }
    final text = await codec.export();
    if (text != _written || !names.contains(ownFile)) {
      await store.write(ownFile, text);
      _written = text;
    }
    return unreadable;
  }
}

enum SyncPhase { off, working, done, failed }

class SyncStatus {
  const SyncStatus(this.phase, {this.at, this.unreadable = const []});

  final SyncPhase phase;
  final DateTime? at;
  final List<String> unreadable;
}

/// Syncs at start, soon after each change, and every minute.
class SyncNotifier extends Notifier<SyncStatus> {
  Synchronizer? _synchronizer;
  Timer? _soon;
  bool _running = false;
  bool _again = false;

  @override
  SyncStatus build() {
    final folder = ref.watch(settingsProvider.select((s) => s.syncFolder));
    final repo = ref.watch(repositoryProvider);
    _synchronizer = null;
    if (folder == null) return const SyncStatus(SyncPhase.off);
    _synchronizer = Synchronizer(
      SnapshotCodec(repo.db),
      FolderStore(folder),
      repo.deviceId,
    );
    final changes = repo.db.tableUpdates().listen((_) {
      _soon?.cancel();
      _soon = Timer(const Duration(seconds: 2), syncNow);
    });
    final regular = Timer.periodic(
      const Duration(minutes: 1),
      (_) => syncNow(),
    );
    _soon = Timer(Duration.zero, syncNow);
    ref.onDispose(() {
      changes.cancel();
      regular.cancel();
      _soon?.cancel();
    });
    return const SyncStatus(SyncPhase.working);
  }

  Future<void> syncNow() async {
    final synchronizer = _synchronizer;
    if (synchronizer == null) return;
    if (_running) {
      _again = true;
      return;
    }
    _running = true;
    SyncStatus result;
    try {
      final unreadable = await synchronizer.run();
      result = SyncStatus(
        SyncPhase.done,
        at: ref.mounted ? ref.read(repositoryProvider).clock() : null,
        unreadable: unreadable,
      );
    } on Object {
      result = SyncStatus(SyncPhase.failed, at: ref.mounted ? state.at : null);
    } finally {
      _running = false;
    }
    if (!ref.mounted) return;
    if (identical(synchronizer, _synchronizer)) state = result;
    if (_again) {
      _again = false;
      await syncNow();
    }
  }
}

final syncProvider = NotifierProvider<SyncNotifier, SyncStatus>(
  SyncNotifier.new,
);
