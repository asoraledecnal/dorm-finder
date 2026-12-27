# Dorm & Internship Finder

Find companies to ask about an internship or OJT in the Philippines, find dorms near them or near your school, then compare
the real monthly cost. For Android and the web. No account.

**Website:** https://asoraledecnal.github.io/dorm-finder/  
**Android:** [download the APK](https://github.com/asoraledecnal/dorm-finder/releases) for Android 7 or later ([why older phones are supported](older-android/README.md))  
**Help:** [user guide](docs/user-guide.md)

![The search page on a laptop](docs/images/search.png)

![Dorm Finder on a phone-sized screen](docs/images/phone.png)

Status: the website is 0.13.0 and the Android app is 0.12.0. Both are test versions, like every version before 1.0.0. The automated tests pass. The first tests on a real phone pass. The other phone tests and the tests with students are not done yet.

**Real monthly cost = rent + water + electricity + Wi-Fi + monthly fare.** The deposit is shown separately.

**The dorm list has no prices yet.** It has 760 dorms and boarding houses from OpenStreetMap. Many dorms are missing, and
entries can be old or wrong.

**The company list does not say who accepts OJT students.** It has 9,031 companies and agencies, also from OpenStreetMap. Ask
the company first.

## Features

- Find companies near a place by field, such as IT, engineering or finance. You can type `IT company OJT in Makati`.
- Open a company and find the dorms near it.
- Save a company, or add your own, and track it as To ask, Applied, Accepted or Rejected, with notes.
- Search by school, workplace, industrial park, city or barangay. Short names such as PUP, UPLB and FPIP work. The search works offline.
- Find dorms near you with GPS. The app reads the location only when you tap the button.
- See the results nearest first, as a list or on a map. The map needs internet.
- Save a dorm, then add its price to compare it.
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

The search reads three lists inside the app, made from OpenStreetMap by `tool/fetch_places.py`. The only thing loaded from the
internet is the map pictures.

There is no server. Money is stored as whole centavos, so totals are exact. Deleting a dorm also deletes its costs, photos
and answers.

| Folder | Contents |
|---|---|
| `lib/search/` | Search, distance and GPS |
| `assets/data/` | The dorm, company and place lists, with their [licence](assets/data/README.md) |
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
| [Test sheet for 0.12.0, on a phone](docs/6-test-sheet.md) | Claude Code |

The agents ran in [this n8n workflow](https://github.com/asoraledecnal/n8n-app-lifecycle). They also wrote starter code for
adding a dorm and its cost. The rest was built with Claude Code. The project owner chose the project, approved the design
and removed Windows. The agents' documents still mention Windows.

Changes from the design:

- The oldest Android version is 7, not 10. See [older Android phones](older-android/README.md).
- A fifth small table remembers which dorm an open camera belongs to, so a photo is not lost if Android closes the app.
- The website's security policy is in `index.html`, so it works on hosts that do not allow custom headers.

- The app now also finds companies for an internship or OJT (0.11.0).
- The app now searches for dorms (0.10.0). The agents' requirements ruled that out for the first version.
- The app now uses the internet for the map, and location for "Dorms near me".

## Before many people use it

- The map uses OpenStreetMap's own servers. Their [tile policy](https://operations.osmfoundation.org/policies/tiles/) allows
  light use only, so a public launch needs another map provider.
- To report a wrong dorm or ask for a removal, open an [issue](https://github.com/asoraledecnal/dorm-finder/issues).

## Licences

The dorm, company and place data is © OpenStreetMap contributors, under the
[Open Database License](https://opendatacommons.org/licenses/odbl/1-0/).

The city photos are from Wikimedia Commons. See the [photo credits](assets/photos/README.md).

Noto Sans is under the SIL Open Font License (`assets/fonts/OFL.txt`). The app lists all package licences under **About and
privacy**.
