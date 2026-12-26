# Design: Dorm Finder

## 1. Summary
Dorm Finder is one Flutter app for Android, web and Windows. There is no server, account or sync. All data stays in one local database on each device or browser.

This design covers all Must and Should requirements. Items marked *(assumption)* need checking.

### Changes and clarifications to earlier documents

| Item | Change | Why |
|---|---|---|
| NFR-8 test | The app opens the phone's own camera app, so it needs no camera permission. New test: check that the release build does not request camera permission. Cancel the camera, then add a dorm and a gallery photo. | Asking for no permission is safer. There is no app prompt to refuse. |
| FR-19 notice | Add for Windows: "Deleting the app folder does not delete your data. Delete the data folder too." About shows its location. | The Windows version is a ZIP file, and its data is stored elsewhere. |
| FR-1 and FR-14 | The dorm list and compare screen are one screen. | There is less to build and less to learn. |
| FR-1 name | Limit the name to 100 characters. | The requirements set no limit. |

## 2. Screens and user flow

```text
Compare (home) --Add--> Dorm form --Save--> Dorm page
   |     |                  ^                 |    |
   |     +--tap a dorm------|---------------> |    +--> Photo viewer
   |                        +------Edit-------+
   +--> About
```

**1. Compare (home)**
- Empty list: "Compare dorms you have already found. This app does not search for listings." It also shows an **Add dorm** button.
- Each dorm shows its name, real monthly cost, travel time, deposit and status.
- Narrow windows show cards. Windows 840 px or wider show a table. Large text always uses cards.
- Sort by cost (default) or travel time. Unknown values go last. Ties sort by name.
- A "Hide rejected" switch is included.

**2. Dorm form (add and edit)**
- Fields: name, rent, water, electricity, Wi-Fi, monthly fare, deposit and travel time.
- Water, electricity and Wi-Fi offer Amount, Included in rent or Unknown.
- Rent, fare and deposit offer Amount or Unknown.
- An empty cost is saved as Unknown.
- Each amount has an "Estimate" checkbox.
- The fare helper multiplies the daily round-trip fare by travel days (0 to 31). It fills in the monthly fare. Its inputs are not saved.
- Errors appear beside the field. Nothing saves until they are fixed.

**3. Dorm page**
- **Cost:** shows the breakdown, total and separate deposit. An example is "Incomplete: water". Estimates are labelled.
- **Status:** New, Contacted, Visited or Rejected.
- **Photos:** up to 5. A short tip says "Ask first. Avoid people and IDs."
- **Notes:** up to 2,000 characters, with a Save button.
- **Checklist:** 10 items with Yes, No or Not checked. It shows "7 of 10 checked".
- **Actions:** Edit and Delete. Delete asks for confirmation.

**4. Photo viewer:** view or delete one photo.

**5. About:** the full FR-19 privacy notice and data loss warnings, available offline.

**Saving rules**
- Status and checklist answers save on each tap.
- If a save fails, the app shows an error and keeps the typed text. A failed tap returns to its saved value.
- Leaving with unsaved text asks the user first.

## 3. Technology

| Part | Choice | Why |
|---|---|---|
| App | Flutter and Dart | Required. One codebase serves all platforms. |
| Database | SQLite through `drift` | It works on all three platforms. It can save or delete related data together. |
| Photo selection | `image_picker` | Camera or gallery on Android, and a file picker on web and Windows. |
| Photo cleaning | `image` | Resizes photos and removes hidden data. |
| Data folder | `path_provider` | Finds the private app folder on Android and the app data folder on Windows. |
| Screen updates | Flutter's built-in tools and `drift` streams | No extra state package is needed. |
| Web offline | Small custom service worker | Saves all app files after the first visit. |
| Web hosting | Cloudflare Pages free plan *(assumption: limits still fit)* | Supports the HTTPS and security headers needed here. |
| Sharing | APK for Android, ZIP for Windows | No store fee. |

Package support for each platform is from general knowledge. Confirm it during days 1–2.

**Web setup**
- Bundle the Flutter engine, SQLite files and fonts. Load nothing from outside servers.
- Use a font that includes the ₱ sign.
- Set the cross-origin isolation headers that SQLite's faster browser storage may need.
- Ask the browser for persistent storage. It may refuse.
- Show "Ready for offline use" only after all files are cached.

## 4. Data model

```text
dorms 1 ---- 0..6  dorm_costs
      1 ---- 0..10 checklist_answers
      1 ---- 0..5  photos
```

| Table | Fields |
|---|---|
| **dorms** | `id` (key), `name` (required), `travel_minutes` (0–600 or empty), `notes`, `status` (default New), `created_at` |
| **dorm_costs** | `dorm_id` + `type` (key), `centavos` (0–99,999,999), `is_included`, `is_estimate` |
| **checklist_answers** | `dorm_id` + `item_no` 1–10 (key), `answer` (Yes or No) |
| **photos** | `id` (key), `dorm_id`, `jpeg` (image data), `created_at` |

**Rules**
- Cost types are rent, water, electricity, Wi-Fi, fare and deposit.
- No cost row means Unknown. No checklist row means Not checked.
- "Included" is allowed only for water, electricity and Wi-Fi. Its amount is 0, and it cannot be an estimate.
- Money is stored as whole centavos. Typed text is converted without decimal-point number types. More than 2 decimal places is an error.
- Deleting a dorm deletes all its linked rows in one step. Foreign keys must be turned on.
- The 5-photo limit is checked again when saving.
- Photos stay in the database, so there are no separate files to lose or leave behind.
- The compare screen never loads photos. This helps meet the 2-second target.
- Future updates must migrate data. The app must never reset the database after an error.

### Cost calculation

```text
monthly types = rent, water, electricity, Wi-Fi, fare
missing       = monthly types with no cost row
total         = sum of the known monthly costs

if missing is empty: show total
otherwise:           show "Incomplete: " + missing names
if any monthly cost is an estimate: add "estimate"
```

The deposit is never part of this calculation.

### Photo steps
1. Pick a photo. Refuse files over 20 MB or a sixth photo.
2. Decode it. If the type is not supported, ask for JPG or PNG.
3. Correct its rotation. Resize the longest side to at most 1,600 px.
4. Clear all hidden data, including GPS. Save as a new JPEG.
5. Store it, then delete any temporary copy made by the app.

On Android, recover a pending photo if the system closed the app while the camera was open. The user's original gallery file is not changed.

## 5. Architecture

```text
+---------------- User's device or browser ----------------+
|                                                          |
|  Screens: Compare | Form | Dorm page | Photo | About     |
|       |                                    |             |
|       v                                    v             |
|  Logic: validation, cost, sort      Photo service        |
|       |                             (resize, clean)      |
|       v                                    |             |
|  Dorm repository <-------------------------+             |
|       |                                                  |
|       v                                                  |
|  SQLite: app folder (Android, Windows)                   |
|          browser storage (web)                           |
+----------------------------------------------------------+
                 ^
                 | App files only, over HTTPS (web only)
          Static web host
```

- Screens never access the database directly.
- Cost, sorting and validation are plain Dart functions, so they are easy to test.
- Tests can replace the repository with one that fails. This covers NFR-9.

**Suggested folders:** `screens/`, `logic/`, `data/` and `photos/`.

## 6. Security and privacy controls

| Area | Control |
|---|---|
| Access | There is no login. Android and browser storage are separated from other apps and sites. On Windows, the user's Windows account protects the data. |
| Data on device | It is not separately encrypted. About says so and advises a screen lock. |
| Android network | The release build has no internet permission. Check the final merged manifest, because packages can add permissions. |
| Android backup | Set `allowBackup` to false. Exclude all app data from cloud backup and device transfer in the rules files for older and newer Android versions. |
| Web network | Use HTTPS. A Content Security Policy allows connections only to the app's own site. This also blocks outside font downloads. |
| Windows storage | Use the app data folder, not Documents. Documents may sync to a cloud service. |
| Photos | Remove hidden data before saving. Never save the original as a fallback. |
| Input | Check all limits before saving. Show names and notes as plain text. Use `drift` queries with safe parameters. |
| Deletion | Confirm first, then remove all linked data. Turn on SQLite secure delete where supported. |
| Logs | No analytics or crash reporting. Never log names, notes, costs or photos. |
| Packages | Use few packages. Commit the lock file and review updates. |
| Release | Keep the Android signing key out of the code repository. Store a protected backup. Share downloads from one official page with SHA-256 checksums. |

## 7. Risk table

Score = likelihood × impact. Low is 0.01–0.09, medium is 0.10–0.29 and high is 0.30–0.81. The ratings are judgments, not measurements.

| ID | Risk | Likelihood | Impact | Score | Level | Treatment |
|---|---|---:|---:|---:|---|---|
| R1 | Three platforms do not fit in 3 weeks | 0.6 | 0.7 | 0.42 | High | **Mitigate:** check platforms by day 2. Cut Should items first, then ask the owner to move a platform. |
| R2 | Data is lost with the device, app or browser data | 0.4 | 0.8 | 0.32 | High | **Mitigate:** warn in About and request persistent web storage. The owner accepts the remaining risk, as export is out of scope. |
| R3 | Web photos, storage or offline use fail, including with two tabs open | 0.5 | 0.6 | 0.30 | High | **Mitigate:** test reload, offline use and two tabs by day 2. Move web to 1.1.0 if it fails and the owner agrees. |
| R4 | Photos or notes hold other people's personal data | 0.4 | 0.5 | 0.20 | Medium | **Mitigate:** show the photo tip and privacy notice. Keep data local and easy to delete. |
| R5 | A wrong total leads to a bad choice | 0.2 | 0.9 | 0.18 | Medium | **Mitigate:** use whole centavos and at least 10 agreed test cases. |
| R6 | An app update damages saved data | 0.2 | 0.8 | 0.16 | Medium | **Mitigate:** use database versions and test updates with old data. |
| R7 | Someone reads data on an unlocked device | 0.3 | 0.5 | 0.15 | Medium | **Accept:** a separate lock adds work. About explains the risk and advises a screen lock. |
| R8 | A saved photo keeps its GPS location | 0.2 | 0.7 | 0.14 | Medium | **Mitigate:** clear hidden data and test saved copies on each platform. |
| R9 | The Android signing key is lost or leaked | 0.2 | 0.7 | 0.14 | Medium | **Mitigate:** keep it out of the repository with a protected backup. |
| R10 | Android backup copies private data | 0.2 | 0.6 | 0.12 | Medium | **Avoid:** turn off backup and transfer, then run the restore test. |
| R11 | Storage is full or a save fails | 0.2 | 0.6 | 0.12 | Medium | **Mitigate:** shrink photos, show an error and keep typed text. |
| R12 | The web app contacts outside servers | 0.3 | 0.4 | 0.12 | Medium | **Mitigate:** bundle all files, set the security policy and check traffic. |
| R13 | Install warnings stop users or hide a fake copy | 0.4 | 0.3 | 0.12 | Medium | **Mitigate:** use one official page, checksums and short install steps. |
| R14 | A package is harmful or breaks | 0.1 | 0.8 | 0.08 | Low | **Mitigate:** use few packages and lock their versions. |
| R15 | The web host is down | 0.2 | 0.2 | 0.04 | Low | **Accept:** the cached app still opens offline. |

## 8. Requirement coverage

| Requirement | Covered by |
|---|---|
| FR-1 to FR-3 | Dorm form, input rules, `dorms` and `dorm_costs` |
| FR-4 | Edit, confirmed delete and linked deletion |
| FR-5, FR-6 | Estimate checkbox and fare helper |
| FR-7, FR-8 | Photo steps, photo viewer and `photos` |
| FR-9 | Notes on the dorm page |
| FR-10, FR-11 | Checklist, using the 10 items in the requirements, and its count |
| FR-12, FR-13 | Cost calculation |
| FR-14 to FR-16 | Compare screen, sorting and filter |
| FR-17 | Status on the dorm page |
| FR-18, FR-19 | Empty list message and About |
| NFR-1, NFR-2 | Local database and web service worker |
| NFR-3 | Whole centavos and separate cost logic |
| NFR-4 | Photos are not loaded on Compare |
| NFR-5 | Five simple screens; confirm in the 5-student test |
| NFR-6 | No server or analytics, no Android internet permission, and the web policy |
| NFR-7, NFR-8 | Photo cleaning and the phone's camera app |
| NFR-9 | Saving rules and a failing test repository |
| NFR-10 | Cards, table and scrolling pages; check at 200% text |
| NFR-11 | Set Android 10 as the minimum; test all listed systems |
| NFR-12 | Free tools; confirm hosting limits before release |
| NFR-13 | Android backup controls and restore test |

## 9. Checks before full development

Finish these by the end of day 2:

1. Save one photo on each platform. Restart and confirm it remains.
2. Confirm the saved photo has no GPS data.
3. Load the web app, go offline and reload. Check that ₱ displays correctly.
4. Open two web tabs and save in both. Check that no data is lost.
5. Ask the project owner to confirm the platforms, Windows-only desktop and the FR-19 change.
6. Review the user answers on bills, fare, advance rent and sync.

If the answers change the cost formula, update the requirements and data model before day 3.