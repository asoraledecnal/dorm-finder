# Why there is a version for older Android phones

Dorm Finder 0.9.1 runs on Android 7 and later. Version 0.9.0 needed Android 10 and a 64-bit phone.

## What happened

The first install on a real phone failed. The phone was an old one, and Android showed this message:

> There was a problem parsing the package

The APK on GitHub was checked again. The download was complete, its checksum matched the original and its signature was
valid. The most likely cause was the minimum Android version: Android shows this message when a phone is older than the app
allows. The phone's exact Android version was not recorded at that point, so this cause is likely but not proven.

## Why support older phones

- **The users are students.** Many use an older or handed-down phone. An app that helps people save on rent should not need
  a new phone.
- **Android 10 was an assumption.** The [requirements](../docs/2-requirements.md) mark it as "assumed" (NFR-11). No feature
  in the app needs it.
- **The cost is small.** It took build settings only. The features and screens are the same.

## What changed

| | 0.9.0 | 0.9.1 |
|---|---|---|
| Oldest Android | 10 (API 29) | 7 (API 24) |
| Phone type | 64-bit ARM | 32-bit and 64-bit ARM |
| APK size | 21.6 MB | 39.2 MB |

The APK is larger because it holds the app code twice, once for each phone type. One file for all phones is easier to
install than a choice between two.

Android 7 is the limit because it is the oldest version that Flutter 3.50 supports. On Android 6 or older, try the
[website](https://asoraledecnal.github.io/dorm-finder/). It needs a recent browser.

## Where the code is

There is no separate copy of the app. The same code makes the APK for old and new phones:

- `minSdk = 24` in [`android/app/build.gradle.kts`](../android/app/build.gradle.kts)
- this build command:

```bash
flutter build apk --release --target-platform android-arm,android-arm64
```

## What was checked

| Check | Result |
|---|---|
| 64 automated tests and `flutter analyze` | Pass |
| The APK allows Android 7 | Pass |
| App code for 32-bit and 64-bit ARM is in the APK | Pass |
| Flutter and SQLite libraries are built for Android 7 or older | Pass |
| Signature is valid, with the same test key as 0.9.0 | Pass |
| Install and use on an old phone | **Not done yet** |

## Install it

Get `dorm-finder-0.9.1.apk` from the [0.9.1 release](https://github.com/asoraledecnal/dorm-finder/releases/tag/v0.9.1) and
follow the [user guide](../docs/user-guide.md).
