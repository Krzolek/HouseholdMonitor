import 'package:flutter_test/flutter_test.dart';
import 'package:household_monitor/data/settings.dart';

void main() {
  const mine = DeviceSettings(
    language: 'pl',
    theme: AppTheme.dark,
    layout: TodayLayout.onePerson,
    hideDone: true,
    memberId: 'ann',
    giverName: 'Dad',
    syncFolder: r'C:\shared',
    reminders: true,
  );

  test('survives storage', () {
    expect(DeviceSettings.fromJson(mine.toJson()).toJson(), mine.toJson());
    expect(DeviceSettings.fromJson(const {}).theme, AppTheme.system);
  });

  test('a profile carries the view and nothing personal', () {
    final text = mine.exportProfile();
    expect(text, isNot(contains('Dad')));
    expect(text, isNot(contains('shared')));
    const other = DeviceSettings(giverName: 'Mum', syncFolder: '/mum');
    final result = other.importProfile(text);
    expect(result.layout, TodayLayout.onePerson);
    expect(result.language, 'pl');
    expect(result.giverName, 'Mum');
    expect(result.syncFolder, '/mum');
    expect(result.reminders, isFalse);
  });

  test('other files are refused', () {
    for (final text in ['', '{}', '[]', '{"format":"household-monitor"}']) {
      expect(() => mine.importProfile(text), throwsFormatException);
    }
  });
}
