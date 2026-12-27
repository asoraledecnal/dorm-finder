# Test results, version 0.9.1

Checked December 26 and 27, 2026. The automated tests and the APK checks are for 0.9.1. The line coverage and the Chrome
tests are from 0.9.0, which has the same app code except for the version number.

**Release decision: not ready for 1.0.0.** The automated and Chrome tests pass. Tests on a real phone and with students are
not done.

## Automated tests

64 of 64 pass. `flutter analyze` finds no problems. Line coverage was 91.4%, without generated code and test builds.

| Area | Requirements |
|---|---|
| Amounts, travel time, fare helper and totals | FR-3, FR-6, FR-12, FR-13, NFR-3 |
| Database: save, edit, linked delete, photo limit, failed edits | FR-1, FR-2, FR-4, FR-7, FR-10, NFR-9 |
| Photo cleaning: GPS removed, rotation, size, bad files | FR-7, NFR-7 |
| Screens: add, edit, delete, notes, checklist, status, sorting, photos, About | FR-1 to FR-19 |
| Every failed save shows an error and keeps the text | NFR-9 |
| All screens at 360 px wide with 200% text | NFR-10, in part |

The screen tests use a simulated photo picker.

## Website in desktop Chrome

| Check | Result |
|---|---|
| Add a dorm. The total is ₱6,000 | Pass |
| Add a 6-megapixel photo. It is there after a reload | Pass, about 3 seconds |
| Turn the server off, reload and add another dorm | Pass, on a local copy |
| Save in one tab. The other tab shows it | Pass |
| Requests go only to the app's own address | Pass |

The public website passed the same checks, except the offline one. A second run there timed out because the connection to
GitHub Pages was slow.

## Android APK, inspected but not run

| Check | Result |
|---|---|
| No internet or camera permission | Pass |
| Backup is off, with rules against cloud backup and device transfer | Pass |
| Android 7 is the oldest version allowed (0.9.0: Android 10) | Pass |
| 32-bit and 64-bit ARM code is included | Pass |

Version 0.9.0 did not install on an old phone. See [older Android phones](../older-android/README.md).

## Not done

- Any test on a real Android phone, including the camera, speed, restart and restore (F-32, P-01, P-02, S-05)
- The test with 5 students (NFR-5)
- Edge, Firefox, Safari and a phone browser
