# Architecture

```
lib/
  domain/     Pure Dart rules: amounts, schedules, limits, body calculations
  data/       SQLite database, repository, backup, sync, device settings
  features/   Screens, one folder per area
  l10n/       Translation files (.arb)
test/         Mirrors lib/
tool/         Scripts used by CI
```

`domain` depends on nothing else. `features` reach storage only through the
repository.

## Data model

| Table | Holds |
|---|---|
| members | Name, birth date, sex, which measurements to show |
| medicines | The bank: name, kind, default dose and times |
| packages | One box or bottle: last count, unit, expiry date |
| plans | A medicine linked to a member, with dated revisions of its schedule |
| dose_logs | One taken or skipped dose, with the amount actually given |
| measurements | One value in a canonical unit (kg, cm, °C, ...) |

- **Plan revisions.** A plan is a list of schedules, each with a start date.
  Editing adds a revision from today, so earlier days still show the old one.
- **Amounts** are exact fractions stored as text (`1/2`).
- **Stock** is a count of each package at a moment. `leftIn` replays the doses
  taken since, using the package that expires first, so doses recorded on two
  devices are both subtracted after a sync. Changing or removing a package stores
  what is left in the others as a new count, or past doses would move to them.
- **Days** are local calendar dates (`2026-12-23`); **moments** are UTC milliseconds.

## Changing the database

Raise `schemaVersion`, add the step to `onUpgrade`, then run:

```
dart run build_runner build
dart run drift_dev schema dump lib/data/database.dart drift_schemas/
dart run drift_dev schema generate drift_schemas/ test/data/schema/
```

New columns must be nullable or have a default, so older backups still load.
Add a case to `test/data/migration_test.dart`.

## Medicine names

`assets/medicine_names.txt` is built by `tool/update_medicine_names.dart` from the
official Polish register. The supplement hints in `lib/domain/name_hints.dart` are
written by hand: the public supplement register holds many test and personal
entries.

## Sync

Every row has a random id, `updated_at`, `updated_by` (a device id) and a
`deleted` flag. A snapshot is all rows as JSON. Each device writes only its own
snapshot to the shared location and reads the others. For each row the newest
`(updated_at, updated_by)` wins. Merging is idempotent and independent of order.

Backup uses the same format. Storage locations implement one small interface, so
the merge code is the same for a folder and for Google Drive.
