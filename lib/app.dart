import 'package:material_ui/material_ui.dart';

import 'l10n/app_localizations.dart';

class HouseholdApp extends StatelessWidget {
  const HouseholdApp({super.key, this.locale});

  final Locale? locale;

  @override
  Widget build(BuildContext context) => MaterialApp(
    locale: locale,
    onGenerateTitle: (context) => AppLocalizations.of(context).appTitle,
    localizationsDelegates: const [
      AppLocalizations.delegate,
      ...GlobalMaterialLocalizations.delegates,
    ],
    supportedLocales: AppLocalizations.supportedLocales,
    home: Builder(
      builder: (context) => Scaffold(
        appBar: AppBar(title: Text(AppLocalizations.of(context).appTitle)),
      ),
    ),
  );
}
