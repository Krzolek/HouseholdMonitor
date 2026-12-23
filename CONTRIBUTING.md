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

## Adding a language

Copy `lib/l10n/app_en.arb` to `app_<code>.arb` and translate the values. A test
fails if any text is missing.
