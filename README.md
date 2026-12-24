# Household Monitor

A free, private, offline-first app for tracking medicines, supplements and body
measurements for everyone in a household. Android and Windows; iOS later.
English and Polish.

- **No account and no server.** Data stays on your device unless you choose to
  export or sync it.
- **Not a medical device.** The app records what you enter. It never recommends
  a dose. Always follow your doctor, pharmacist or the leaflet.

## Install

Get the newest files from [Releases](https://github.com/Krzolek/HouseholdMonitor/releases).

- **Android 7 or newer:** open the `.apk` and allow installing from this source.
- **Windows 10 or 11 (64-bit):** unpack the `.zip` and start `household_monitor.exe`.
  The app is not signed, so Windows may ask: *More info → Run anyway*.

Updating keeps your data. Google Drive sync is not included yet. To move data between devices, save a
backup file on one and open it on the other with *Merge*. PCs can also share a
folder.

## Documents

| Document | Contents |
|---|---|
| [Project description](docs/PROJECT.md) | Goals, requirements, decisions |
| [Roadmap](docs/ROADMAP.md) | Milestones and their acceptance criteria |
| [Architecture](docs/ARCHITECTURE.md) | Code layout, data model, sync design |
| [Sync options](docs/SYNC.md) | How a household can share data, compared |
| [Privacy](docs/PRIVACY.md) | What is stored, and where |
| [Contributing](CONTRIBUTING.md) | Setup, checks, adding a language |

## Licence

[MIT](LICENSE). Dependencies are checked in CI and must be permissively licensed.

Medicine name hints come from
[Rejestr Produktów Leczniczych](https://dane.gov.pl/pl/dataset/397) by Centrum
e-Zdrowia, [CC BY 4.0](https://creativecommons.org/licenses/by/4.0/), reduced to
names of products sold in pharmacies.

The PDF report uses [Roboto](https://github.com/googlefonts/roboto-2), Apache License 2.0.
