# Project description

## Goal

Make it quick to record, every day, which medicines and supplements each member
of a household took, and to keep their weight and other measurements.

## Principles

1. **Daily use first.** The app opens on today's medicines. A regular dose takes
   one tap. Everything else is one level deeper.
2. **Local first.** Every device has a complete copy and works without internet.
3. **Private.** No analytics, crash reporting, ads or servers. The only network
   use will be the user's own Google Drive, and only if they turn it on.
4. **History is never rewritten.** Changing a plan affects today onwards. Each
   record keeps the dose that was actually given.
5. **The app does not give medical advice.** Limits are entered by the user.

## Requirements

### Members
- Any number of members, each with their own plans and measurements.
- Optional birth date and sex, used only to decide whether adult BMI and
  waist-to-hip categories apply.

### Medicine bank
- One shared list of medicines and supplements, with a default dose and times.
- A bank entry can be linked to many members, each with a different plan.
- Doses are exact fractions with a unit: ½ tablet, 5 ml, 1 teaspoon (5 ml),
  1 tablespoon (15 ml). Each time of day can have its own amount.
- Schedules: daily, chosen weekdays, every N days; optional end date.
- On-demand medicines record the time given, with optional user-entered minimum
  gap and daily maximum.

### Taking medicines
- Tick, skip, undo, and record a changed dose or time. Earlier days can be filled in.
- "Take all" for one person and part of the day.
- Warning when an on-demand dose breaks an entered limit.
- View by household or by person. The choice is remembered on the device.

### Measurements
- Weight and height by default. Others are ticked per member.
- BMI and waist-to-hip ratio are calculated. Categories are shown for adults only.
- Charts over 3 months, a year or all time.
- A PDF report for a doctor with medicines, doses and measurements.

### Data
- Local storage; backup to and restore from a file; view settings as a profile file.
- Sync through a chosen folder (PC) and Google Drive.

### Languages
- English and Polish. All text lives in translation files.

## Decisions

| Topic | Decision | Reason |
|---|---|---|
| Framework | Flutter | One codebase for Android, Windows and iOS; BSD licence |
| Storage | SQLite through Drift | Offline, transactional, tested migrations |
| Sharing | One household Google account | Drive's narrow permission does not expose files shared by other accounts |
| Sync | One file per device, merged locally | Devices never overwrite each other |
| Encryption | Optional household passphrase for Drive | Losing it means losing the Drive copy, so it is a choice |
| Bank | Optional packages, each with an amount and expiry date | Doses come from the one that expires first |
| App lock | The device's own fingerprint or PIN | No separate PIN to forget or to store |
| Report | PDF made on the device, saved as a file | Nothing is sent anywhere |
| Licence | MIT | Simple, compatible with app stores |
| Distribution | GitHub Releases | Free; Play Store remains possible |

## Known limits

- A double dose cannot be detected while another device has not synced.
- BMI percentiles for children are not included.
- Android may delay reminders unless exact alarms are allowed.
- From 2027 Android is due to require developer verification for apps installed
  outside Google Play.
