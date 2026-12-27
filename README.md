# Dorm Finder

Compare the real monthly cost of dorms you have already found. For Android and the web. It works offline and has no account.

**Website:** https://asoraledecnal.github.io/dorm-finder/  
**Android:** [download the APK](https://github.com/asoraledecnal/dorm-finder/releases) for Android 7 or later ([why older phones are supported](older-android/README.md))  
**Help:** [user guide](docs/user-guide.md)

![Dorm Finder on a phone-sized screen](docs/images/phone.png)

Status: 0.9.1, a test version. The website is still 0.9.0, with the same features. The automated tests pass. Tests on a real phone and with students are not done yet.

**Real monthly cost = rent + water + electricity + Wi-Fi + monthly fare.** The deposit is shown separately.

## Features

- Add a dorm with rent, bills, fare, deposit and travel time. A cost can be unknown, included in rent or an estimate.
- Add up to 5 photos and notes from a visit. GPS and other hidden data are removed from saved photos.
- Answer a checklist of 10 safety and house rule items.
- Compare dorms by monthly cost or travel time.
- Mark a dorm as New, Contacted, Visited or Rejected.

## Build it

You need Flutter 3.50 or later and Python 3.

```bash
flutter pub get
dart run build_runner build      # creates lib/data/database.g.dart
flutter analyze
flutter test
flutter build apk --release --target-platform android-arm,android-arm64
python3 tool/build_web.py        # website in build/web
```

Use `tool/build_web.py`, not `flutter build web`. It adds the file list that offline use needs.

`web/sqlite3.wasm` and `web/drift_worker.js` come from the `drift` 2.36.0 package. Copy them again when you update `drift`.

Test builds with 20 sample dorms, or where every save fails, are in `lib/dev/main_test_build.dart`.

## How it works

    screens -> logic (input rules, cost, sorting)
       |
       +---> photo service (resize, remove hidden data)
       |          |
       +----------+--> repository -> SQLite on the device or in the browser

There is no server. Money is stored as whole centavos, so totals are exact. Deleting a dorm also deletes its costs, photos
and answers.

| Folder | Contents |
|---|---|
| `lib/logic/` | Input rules, cost calculation, sorting and checklist items |
| `lib/data/` | Database tables and the repository |
| `lib/photos/` | Photo picker and cleaning |
| `lib/screens/` | All screens |
| `web/` | Offline support (`sw.js`, `offline.js`) and the browser database files |
| `test/` | Automated tests |
| `older-android/` | Why and how the app supports older Android phones |

## Documents

| Document | Written by |
|---|---|
| [User guide](docs/user-guide.md) | Claude Code |
| [Project brief](docs/1-project-brief.md) | Claude agents in n8n |
| [Requirements](docs/2-requirements.md) | Claude agents in n8n |
| [Design](docs/3-design.md) | Claude agents in n8n |
| [Test plan](docs/4-test-plan.md) | Claude agents in n8n |
| [Test results](docs/5-test-results.md) | Claude Code |

The agents ran in [this n8n workflow](https://github.com/asoraledecnal/n8n-app-lifecycle). They also wrote starter code for
adding a dorm and its cost. The rest was built with Claude Code. The project owner chose the project, approved the design
and removed Windows. The agents' documents still mention Windows.

Changes from the design:

- The oldest Android version is 7, not 10. See [older Android phones](older-android/README.md).
- A fifth small table remembers which dorm an open camera belongs to, so a photo is not lost if Android closes the app.
- The website's security policy is in `index.html`, so it works on hosts that do not allow custom headers.

## Licences

Noto Sans is under the SIL Open Font License (`assets/fonts/OFL.txt`). The app lists all package licences under **About and
privacy**.
