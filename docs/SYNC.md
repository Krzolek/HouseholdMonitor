# Sharing data in a household

Each option carries the same files. The app already writes one file per device and
merges the others, so changing the transport later does not change the data.

| Option | Works away from home | Phones | Cost | Who can read the data | Effort for the household |
|---|---|---|---|---|---|
| A. Google Drive, one shared Google account | Yes | Yes | Free | That account; nobody else with a passphrase | Sign in once on each device |
| B. Google Drive, own accounts and a shared folder | Yes | Yes | Free | Invited accounts; nobody else with a passphrase | Sign in, invite, accept |
| C. Folder handled by another app (Syncthing, OneDrive, Nextcloud) | Depends | PCs today; Android needs work | Free | Depends on that app | Set up a second app everywhere |
| D. Directly over home Wi-Fi | No | Yes | Free | Only the devices | Pair with a code |
| E. Own server or NAS (WebDAV) | If reachable | Yes | Server | The owner | High |
| F. Hosted database (Firebase, Supabase) | Yes, instantly | Yes | Free up to a limit | The provider | Low, but breaks the rule that data goes only to Google Drive |

## Recommendation

Start with **A**, with the optional passphrase, then consider **D** as an addition.

- The Drive permissions for an app's own files (`drive.appdata`, `drive.file`) are
  [listed by Google as non-sensitive](https://developers.google.com/workspace/drive/api/guides/api-specific-auth).
  The app cannot see the rest of the Drive.
- **B** is nicer to use, but Google's pages do not say whether an app limited to its
  own files can open one that the same app created under another account. It needs
  a small experiment first. If it works, it can replace A without moving data.
- The Google project must be set to *In production*. In *Testing*, sign-in
  [expires after 7 days](https://developers.google.com/identity/protocols/oauth2).

## What to expect from A

- A device sends a change a few seconds after it is recorded, and reads the others'
  changes when the app opens and about once a minute while it stays open.
- With the app closed, Android allows background work only now and then. A phone
  may therefore still remind about a dose that somebody has just given. Opening the
  app updates it. **Look at the app before giving a dose that someone else may have
  given.**
- Offline use keeps working. If two people record the same dose, both records stay
  and the app points it out.
- The app needs internet permission from then on. Sync stays off until turned on.
- If the passphrase is lost, the files on Drive cannot be read. The data on each
  device is not affected, so sync can be set up again.
