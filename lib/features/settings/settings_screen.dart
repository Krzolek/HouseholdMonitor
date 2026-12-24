import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:package_info_plus/package_info_plus.dart';

import '../../data/settings.dart';
import '../../providers.dart';
import '../lock/app_lock.dart';
import '../shared/format.dart';
import '../shared/giver_field.dart';
import '../shared/widgets.dart';
import 'data_section.dart';

/// Each language in its own words. Add new languages here.
const languageNames = {'en': 'English', 'pl': 'Polski'};

class SettingsScreen extends ConsumerWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final settings = ref.watch(settingsProvider);
    final change = ref.read(settingsProvider.notifier).change;
    return Scaffold(
      appBar: AppBar(title: Text(l10n.settings)),
      body: PageBody(
        children: [
          const SizedBox(height: 8),
          GiverField(
            label: l10n.yourName,
            help: l10n.yourNameHelp,
            value: settings.giverName,
            onChanged: (name) => change((s) => s.copyWith(giverName: name)),
          ),
          SectionTitle(l10n.display),
          DropdownButtonFormField<String?>(
            key: ValueKey(('language', settings.language)),
            initialValue: settings.language,
            isExpanded: true,
            decoration: InputDecoration(labelText: l10n.language),
            items: [
              DropdownMenuItem(child: Text(l10n.followDevice)),
              for (final MapEntry(key: code, value: name)
                  in languageNames.entries)
                DropdownMenuItem(value: code, child: Text(name)),
            ],
            onChanged: (code) =>
                change((s) => s.copyWith(language: () => code)),
          ),
          const SizedBox(height: 16),
          DropdownButtonFormField<AppTheme>(
            key: ValueKey(('theme', settings.theme)),
            initialValue: settings.theme,
            isExpanded: true,
            decoration: InputDecoration(labelText: l10n.theme),
            items: [
              for (final (theme, text) in [
                (AppTheme.system, l10n.followDevice),
                (AppTheme.light, l10n.themeLight),
                (AppTheme.dark, l10n.themeDark),
              ])
                DropdownMenuItem(value: theme, child: Text(text)),
            ],
            onChanged: (theme) => change((s) => s.copyWith(theme: theme)),
          ),
          SwitchListTile(
            contentPadding: const EdgeInsets.symmetric(horizontal: 4),
            title: Text(l10n.hideDone),
            value: settings.hideDone,
            onChanged: (on) => change((s) => s.copyWith(hideDone: on)),
          ),
          const SizedBox(height: 8),
          DropdownButtonFormField<int>(
            key: ValueKey(('warnDays', settings.warnDays)),
            initialValue: settings.warnDays,
            isExpanded: true,
            decoration: InputDecoration(labelText: l10n.warnDays),
            items: [
              for (final days in {3, 7, 14, 30, settings.warnDays})
                DropdownMenuItem(
                  value: days,
                  child: Text(l10n.daysBefore(days)),
                ),
            ],
            onChanged: (days) => change((s) => s.copyWith(warnDays: days)),
          ),
          const SizedBox(height: 8),
          const AppLockSwitch(),
          const ReminderSection(),
          const DataSection(),
          SectionTitle(l10n.about),
          Text(l10n.disclaimer),
          const SizedBox(height: 8),
          Text(l10n.namesSource),
          Align(
            alignment: AlignmentDirectional.centerStart,
            child: TextButton(
              onPressed: () async {
                final info = await PackageInfo.fromPlatform();
                if (!context.mounted) return;
                showLicensePage(
                  context: context,
                  applicationName: l10n.appTitle,
                  applicationVersion: info.version,
                );
              },
              child: Text(l10n.licences),
            ),
          ),
        ],
      ),
    );
  }
}
