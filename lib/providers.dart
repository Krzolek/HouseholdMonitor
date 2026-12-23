import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'data/database.dart';
import 'data/repository.dart';
import 'data/settings.dart';
import 'domain/day.dart';

/// Both are replaced at start-up, once storage is open.
final repositoryProvider = Provider<Repository>(
  (ref) => throw UnimplementedError(),
);
final settingsStoreProvider = Provider<SettingsStore>(
  (ref) => throw UnimplementedError(),
);

class SettingsNotifier extends Notifier<DeviceSettings> {
  @override
  DeviceSettings build() => ref.watch(settingsStoreProvider).load();

  Future<void> change(DeviceSettings Function(DeviceSettings) edit) {
    state = edit(state);
    return ref.read(settingsStoreProvider).save(state);
  }
}

final settingsProvider = NotifierProvider<SettingsNotifier, DeviceSettings>(
  SettingsNotifier.new,
);

/// The current time, refreshed so that "today" moves on at midnight.
class NowNotifier extends Notifier<DateTime> {
  @override
  DateTime build() {
    final clock = ref.watch(repositoryProvider).clock;
    final timer = Timer.periodic(
      const Duration(seconds: 30),
      (_) => state = clock(),
    );
    ref.onDispose(timer.cancel);
    return clock();
  }
}

final nowProvider = NotifierProvider<NowNotifier, DateTime>(NowNotifier.new);

final todayProvider = Provider<Day>((ref) => Day.of(ref.watch(nowProvider)));

final membersProvider = StreamProvider<List<Member>>(
  (ref) => ref.watch(repositoryProvider).watchMembers(),
);

final medicinesProvider = StreamProvider<List<Medicine>>(
  (ref) => ref.watch(repositoryProvider).watchMedicines(),
);

final medicineNamesProvider = StreamProvider<Map<String, Medicine>>(
  (ref) => ref.watch(repositoryProvider).watchMedicineNames(),
);

final plansProvider = StreamProvider<List<Plan>>(
  (ref) => ref.watch(repositoryProvider).watchPlans(),
);

final logsProvider = StreamProvider.autoDispose.family<List<DoseLog>, Day>(
  (ref, day) => ref.watch(repositoryProvider).watchLogsOn(day),
);

/// Doses taken from two weeks before a day onwards, newest first.
final takenProvider = StreamProvider.autoDispose.family<List<DoseLog>, Day>(
  (ref, day) =>
      ref.watch(repositoryProvider).watchTakenSince(day.addDays(-14).at(0)),
);

final measurementsProvider = StreamProvider.autoDispose
    .family<List<Measurement>, String>(
      (ref, memberId) =>
          ref.watch(repositoryProvider).watchMeasurements(memberId),
    );
