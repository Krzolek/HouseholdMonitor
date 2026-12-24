import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

import 'repository.dart';

enum AppTheme { system, light, dark }

enum TodayLayout { everyone, onePerson }

/// Choices that belong to this device and are never synced.
class DeviceSettings {
  const DeviceSettings({
    this.language,
    this.theme = AppTheme.system,
    this.layout = TodayLayout.everyone,
    this.hideDone = false,
    this.memberId,
    this.giverName = '',
    this.syncFolder,
    this.reminders = false,
    this.warnDays = 14,
    this.appLock = false,
  });

  factory DeviceSettings.fromJson(Map<String, dynamic> json) => DeviceSettings(
    language: json['language'] as String?,
    theme: AppTheme.values.asNameMap()[json['theme']] ?? AppTheme.system,
    layout:
        TodayLayout.values.asNameMap()[json['layout']] ?? TodayLayout.everyone,
    hideDone: json['hideDone'] as bool? ?? false,
    memberId: json['memberId'] as String?,
    giverName: json['giverName'] as String? ?? '',
    syncFolder: json['syncFolder'] as String?,
    reminders: json['reminders'] as bool? ?? false,
    warnDays: json['warnDays'] as int? ?? 14,
    appLock: json['appLock'] as bool? ?? false,
  );

  /// Null follows the device.
  final String? language;
  final AppTheme theme;
  final TodayLayout layout;
  final bool hideDone;
  final String? memberId;
  final String giverName;
  final String? syncFolder;
  final bool reminders;

  /// How early to point out medicines that run out or expire.
  final int warnDays;

  /// Ask for the device's fingerprint or PIN before showing anything.
  final bool appLock;

  DeviceSettings copyWith({
    String? Function()? language,
    AppTheme? theme,
    TodayLayout? layout,
    bool? hideDone,
    String? Function()? memberId,
    String? giverName,
    String? Function()? syncFolder,
    bool? reminders,
    int? warnDays,
    bool? appLock,
  }) => DeviceSettings(
    language: language == null ? this.language : language(),
    theme: theme ?? this.theme,
    layout: layout ?? this.layout,
    hideDone: hideDone ?? this.hideDone,
    memberId: memberId == null ? this.memberId : memberId(),
    giverName: giverName ?? this.giverName,
    syncFolder: syncFolder == null ? this.syncFolder : syncFolder(),
    reminders: reminders ?? this.reminders,
    warnDays: warnDays ?? this.warnDays,
    appLock: appLock ?? this.appLock,
  );

  Map<String, dynamic> _viewJson() => {
    'language': language,
    'theme': theme.name,
    'layout': layout.name,
    'hideDone': hideDone,
    'memberId': memberId,
  };

  Map<String, dynamic> toJson() => {
    ..._viewJson(),
    'giverName': giverName,
    'syncFolder': syncFolder,
    'reminders': reminders,
    'warnDays': warnDays,
    'appLock': appLock,
  };

  static const _profileFormat = 'household-monitor-view';

  /// Only how things look: not who uses this device or where it syncs.
  String exportProfile() =>
      jsonEncode({'format': _profileFormat, 'view': _viewJson()});

  DeviceSettings importProfile(String text) {
    final Object? json = jsonDecode(text);
    if (json case {
      'format': _profileFormat,
      'view': final Map<String, dynamic> view,
    }) {
      // A file must not be able to turn off the lock.
      return DeviceSettings.fromJson({
        ...toJson(),
        ...view,
        'appLock': appLock,
      });
    }
    throw const FormatException('Not a view profile');
  }
}

class SettingsStore {
  SettingsStore(this._prefs);

  static Future<SettingsStore> open() async =>
      SettingsStore(await SharedPreferences.getInstance());

  final SharedPreferences _prefs;

  /// A random id that names this device's changes when merging.
  Future<String> deviceId() async {
    final known = _prefs.getString('deviceId');
    if (known != null) return known;
    final id = newId();
    await _prefs.setString('deviceId', id);
    return id;
  }

  DeviceSettings load() {
    try {
      final text = _prefs.getString('settings');
      if (text == null) return const DeviceSettings();
      return DeviceSettings.fromJson(jsonDecode(text) as Map<String, dynamic>);
    } on Object {
      return const DeviceSettings();
    }
  }

  Future<void> save(DeviceSettings settings) =>
      _prefs.setString('settings', jsonEncode(settings.toJson()));
}
