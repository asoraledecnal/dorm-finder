# Test results

**Release decision: not ready for 1.0.0.** Tests on a real phone are only partly done, and tests with students are not done.

## Version 0.13.0, website only

Checked December 27, 2026. All 140 automated tests pass, and `flutter analyze` finds no problems. There is no Android app of
this version yet. New: city photos, a laptop layout, clearer distances, and the town found by GPS.

### Accuracy check

| Check | Result |
|---|---|
| Distance formula against the WGS84 earth model, 20,000 pairs up to about 14 km | At most 0.55% off |
| Town named for a position, on 650 dorms with a known town | 95.8% right, up from 86.8% |
| First result of 54 searches, such as UST, FPIP and Lipa | All 54 right |
| Town centers against Wikidata, 1,386 with the same name within 25 km | 94% within 2 km. The middle value is 0.2 km |
| Entries with an impossible position | None |

| Found | Fixed |
|---|---|
| 137 places were missing, such as First Philippine Industrial Park, LIMA Estate and Cavite Economic Zone | Yes |
| GPS could name the neighboring town | Yes, for most. Near a border it can still be wrong |
| "400 m away" did not say from where | Yes. It now says "from the center of Manila" |
| `usc` gave USC Press first | Yes, the university is first |
| Some companies have the wrong field, such as Cognizant under Other | No |
| 25 towns have no province in the data | No |

**Not checked:** whether each dorm and company still exists or is at that spot. OpenStreetMap volunteers added them.

---

## Version 0.12.0

Checked December 27, 2026. 131 of 131 automated tests pass, and `flutter analyze` finds no problems. See the
[test sheet](6-test-sheet.md).

On a real phone, the owner reported that the update kept the saved dorms, and that a saved company, its status and its
notes remain after a restart. GPS and the map also work. 3 of 14 phone cases pass, and 11 are not complete.

---

## Version 0.11.0

Checked December 27, 2026. 124 of 124 automated tests pass, and `flutter analyze` finds no problems. See the
[test sheet](6-test-sheet.md) for each case, the defects found, and the cases to run on a phone.

---

## Version 0.10.0

Checked December 27, 2026. 113 of 113 automated tests pass, and `flutter analyze` finds no problems.

| New automated tests | |
|---|---|
| Search ranking on the real data | 26 things students type, such as UST, ADMU, PGH, MOA and "St Louis University" |
| Data quality | No jails, roads or offices as dorms. No phone numbers in names. All points are in the Philippines |
| Distance | Nearest first, and only within the chosen distance |
| GPS | Read only on tap. Every failure is explained. A late answer does not replace a newer search |
| Map | Credit is visible, pins that overlap open a list, and no internet does not break it |
| Saving | Saved once only. Dorms saved in 0.9 are kept |
| Screens | 360 px wide with 200% text, contrast and touch size, light and dark |

### Reviews

Three Claude agents with separate roles reviewed the version before release: a tester, a security reviewer and a designer.

| Found | Fixed |
|---|---|
| Jails, roads and offices were listed as dorms | Yes. 760 dorms are left from 787 |
| Common short names such as ADMU, PGH and MOA failed | Yes |
| Results opened scrolled down | Yes |
| Wrong city beside some places in Metro Manila | Yes, with the real city borders |
| Private places, and names of private people, were in the data | Yes, removed |
| Map controls were off the screen, and pins covered each other | Yes |
| The privacy text left out the map cache and the location provider | Yes |
| Map pictures could fill 1 GB of the phone | Yes, limited to 60 MB |
| The map address cannot change without an app update | No. Needed before a public launch |

### Website in desktop Chrome, phone size

| Check | Result |
|---|---|
| Search, GPS with a test position, map and dorm page | Pass |
| Location refused | Pass, with a message |
| Search uses no other server. The map loads only from OpenStreetMap | Pass |
| Reload with the server off | Pass, on a local copy |

### Android APK, inspected but not run

It allows Android 7 or later, on 32-bit and 64-bit ARM. It asks for internet and location only.

### Not done

- Any test on a real phone, including GPS, the map, calls, directions and speed
- Whether each listed dorm still exists or its phone number works
- Other browsers and screen readers
- The test with 5 students

---

## Version 0.9.1

Checked December 26 and 27, 2026. The automated tests and the APK checks are for 0.9.1. The line coverage and the Chrome
tests are from 0.9.0, which has the same app code except for the version number.

### Automated tests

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

### Website in desktop Chrome

| Check | Result |
|---|---|
| Add a dorm. The total is ₱6,000 | Pass |
| Add a 6-megapixel photo. It is there after a reload | Pass, about 3 seconds |
| Turn the server off, reload and add another dorm | Pass, on a local copy |
| Save in one tab. The other tab shows it | Pass |
| Requests go only to the app's own address | Pass |

The public website passed the same checks, except the offline one. A second run there timed out because the connection to
GitHub Pages was slow.

### Android APK, inspected but not run

| Check | Result |
|---|---|
| No internet or camera permission | Pass |
| Backup is off, with rules against cloud backup and device transfer | Pass |
| Android 7 is the oldest version allowed (0.9.0: Android 10) | Pass |
| 32-bit and 64-bit ARM code is included | Pass |

Version 0.9.0 did not install on an old phone. See [older Android phones](../older-android/README.md).

### Not done

- Any test on a real Android phone, including the camera, speed, restart and restore (F-32, P-01, P-02, S-05)
- The test with 5 students (NFR-5)
- Edge, Firefox, Safari and a phone browser
