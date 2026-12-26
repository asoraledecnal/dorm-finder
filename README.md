# Dorm Finder

Compare the real monthly cost of dorms you have already found. For Android and the web. It works offline and has no account.

**Try it:** https://asoraledecnal.github.io/dorm-finder/

Status: 0.9.0, a test version. The automated tests pass. Tests on a real phone and with students are not done yet.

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
flutter build apk --release --target-platform android-arm64
python3 tool/build_web.py        # website in build/web
```

Use `tool/build_web.py`, not `flutter build web`. It adds the file list that offline use needs.

`web/sqlite3.wasm` and `web/drift_worker.js` come from the `drift` 2.36.0 package. Copy them again when you update `drift`.

Test builds with 20 sample dorms, or where every save fails, are in `lib/dev/main_test_build.dart`.

## Documents

Claude agents in an [n8n workflow](https://github.com/asoraledecnal/n8n-app-lifecycle) wrote the brief, requirements, design and test plan in `docs/`. They still mention Windows. The project owner removed it at the design approval, so this app is for Android and the web only.

Changes from the design:

- A fifth small table remembers which dorm an open camera belongs to, so a photo is not lost if Android closes the app.
- The website's security policy is in `index.html`, so it works on hosts that do not allow custom headers.
