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
| plans | A medicine linked to a member, with dated revisions of its schedule |
| dose_logs | One taken or skipped dose, with the amount actually given |
| measurements | One value in a canonical unit (kg, cm, °C, ...) |

- **Plan revisions.** A plan is a list of schedules, each with a start date.
  Editing adds a revision from today, so earlier days still show the old one.
- **Amounts** are exact fractions stored as text (`1/2`).
- **Days** are local calendar dates (`2026-12-23`); **moments** are UTC milliseconds.

## Sync

Every row has a random id, `updated_at`, `updated_by` (a device id) and a
`deleted` flag. A snapshot is all rows as JSON. Each device writes only its own
snapshot to the shared location and reads the others. For each row the newest
`(updated_at, updated_by)` wins. Merging is idempotent and independent of order.

Backup uses the same format. Storage locations implement one small interface, so
the merge code is the same for a folder and for Google Drive.
