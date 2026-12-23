# Contributing

## Setup

Install the Flutter version in `.flutter-version`, then:

```
flutter pub get
dart run build_runner build
flutter test
```

Building for Windows also needs the Visual Studio C++ build tools. CI builds
Windows, so they are optional.

## Before a pull request

```
dart format lib test tool
flutter analyze
flutter test
dart run tool/check_licenses.dart
```

- Add tests with each change. Use fictional people and data only.
- After a database change, raise `schemaVersion`, add a migration, and export the
  new schema with `dart run drift_dev schema dump lib/data/database.dart drift_schemas/`.
  Never change the exported schema of a released version.

## Useful commands

```
flutter test tool/screenshots_test.dart      # images of every screen
flutter test tool/icons_test.dart            # redraw the app icons
flutter test integration_test -d windows     # the real app on this PC
```

## Releasing

Set the version in `pubspec.yaml`, always raising the number after `+`, update the
changelog, merge, then push a tag such as `v0.1.0`. The release workflow builds,
signs and publishes. Android accepts updates only when they are signed with the
same key, so that key must never be lost.

## Adding a language

Copy `lib/l10n/app_en.arb` to `app_<code>.arb`, translate the values, and add the
language to `languageNames` in `settings_screen.dart`. A test fails if any text is
missing.
