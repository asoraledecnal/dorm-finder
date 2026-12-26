# Test Plan: Dorm Finder

## 1. Scope and status

This plan is for a person to run on release candidate **0.9.0** (days 13–14 of the schedule).

**No test here has been run.** All "Actual" and "Result" cells are blank for the tester to fill in.

**Out of scope:** everything in section 4 of the requirements, such as sync, export, payments and iOS.

### Clarifications to earlier documents

| Item | What this plan does | Why |
|---|---|---|
| NFR-8 | Uses the design's new test, not the original "refuse access" test | The app opens the phone's camera app and asks for no camera permission |
| FR-1, FR-7 | Adds the design's limits: 100-character name, 20 MB photo | The requirements do not state them |
| FR-6 | Assumes a helper result above ₱999,999.99 is rejected | FR-3 sets this limit, but no document covers this case |
| Should items | If FR-6, FR-11 or FR-16 was cut, write "Not built" | The approved plan allows this. It does not block release |

## 2. Setup

### Start testing when
- The build is complete and has a version number.
- `flutter analyze` and `flutter test` pass, as reported by the developer.
- The project owner has agreed the totals in section 4.
- The tester has the items below.

### What the tester needs
- The Android APK, web address and Windows ZIP.
- A **failing-save test build** for F-31.
- A **loaded test build** with 20 dorms and 5 photos each, for P-01 and P-02.
- Photos: 6 normal JPGs, one PNG, one JPG with GPS data, one JPG just under 20 MB, one over 20 MB, and one PDF.
- A tool that shows photo data, and a SQLite viewer.

### Test setups

| Setup | System |
|---|---|
| S1 | Android 10 phone |
| S2 | Mid-range phone with a newer Android version |
| S3 | Current Chrome |
| S4 | Current Edge |
| S5 | Windows 10 PC |
| S6 | Windows 11 PC |

An emulator may replace S1 if no phone is available. Record this if used.

### How to run
1. Run all cases on S2, S3 and S5, unless a case names other setups.
2. Run C-01 on S1, S4 and S6.
3. Make one copy of the case tables for each setup. Write the setup, build, tester and date at the top.
4. Fill in "Actual" with what you saw. Set "Result" to Pass, Fail, Blocked or Not built.
5. Start each case with an empty app, unless it says otherwise.

**Kind:** P = positive, N = negative, B = boundary.

## 3. Requirement links

| Requirement | Priority | Test cases |
|---|---|---|
| FR-1 Add a dorm | Must | F-01, F-02, F-03 |
| FR-2 Cost choices | Must | F-04, F-05 |
| FR-3 Input limits | Must | F-06, F-07, F-08 |
| FR-4 Edit and delete | Must | F-09, F-10, F-11 |
| FR-5 Estimates | Should | F-12 |
| FR-6 Fare helper | Should | F-13, F-14 |
| FR-7 Add photos | Must | F-15, F-16, F-32 |
| FR-8 View and delete photos | Must | F-17 |
| FR-9 Notes | Must | F-18 |
| FR-10 Checklist | Must | F-19 |
| FR-11 Checklist count | Should | F-20 |
| FR-12 Monthly cost | Must | F-21 |
| FR-13 Incomplete total | Must | F-21 |
| FR-14 Compare screen | Must | F-22 |
| FR-15 Sort | Must | F-23, F-24 |
| FR-16 Hide rejected | Should | F-25 |
| FR-17 Status | Must | F-26 |
| FR-18 Empty list message | Must | F-27 |
| FR-19 About screen | Must | F-28 |
| NFR-1 Offline | Must | F-30 |
| NFR-2 Saved data | Must | F-29, R-02, C-04 |
| NFR-3 Correct totals | Must | F-21 |
| NFR-4 Speed | Should | P-01, P-02 |
| NFR-5 Ease of use | Must | U-01 |
| NFR-6 Privacy | Must | S-01, S-02, S-06 |
| NFR-7 Photo privacy | Must | S-03 |
| NFR-8 Permissions | Must | S-04 |
| NFR-9 Storage failure | Must | F-31 |
| NFR-10 Screen sizes and text | Should | U-02, C-02, C-03 |
| NFR-11 Supported systems | Must | C-01 |
| NFR-12 Cost | Must | F-33 |
| NFR-13 No Android backup | Must | S-05 |

## 4. Test data

### Sample dorms

| Field | Dorm A | Dorm B | Dorm C | Dorm D | Dorm E |
|---|---|---|---|---|---|
| Rent | 3,500 | 4,500 | 4,000 | 5,000 | 3,000.25 |
| Water | 300 | Included | Unknown | 200 | 150.25 |
| Electricity | 500 | Included | 600 | 700 | 450.50 |
| Wi-Fi | 400 | Included | Included | 300.50 | Included |
| Monthly fare | 1,300 | 300 | 500 | 0 | 900 |
| Deposit | 3,500 | 4,500 | Unknown | 5,000 | 3,000 |
| Travel (minutes) | 25 | 15 | 10 | Empty | 40 |
| **Expected total** | **₱6,000** | **₱4,800** | **Incomplete: water** | **₱6,200.50** | **₱4,501** |

### Agreed totals for F-21

| No. | Data | Expected total | Actual | Result |
|---|---|---|---|---|
| 1 | Dorm A | ₱6,000 | | |
| 2 | Dorm B | ₱4,800 | | |
| 3 | Dorm C | Incomplete: water | | |
| 4 | Dorm D | ₱6,200.50 | | |
| 5 | Dorm E | ₱4,501 | | |
| 6 | All five monthly costs are 0 | ₱0 | | |
| 7 | Rent 0.10, water 0.20, the other three 0.01 | ₱0.33 | | |
| 8 | All five monthly costs are 999,999.99 | ₱4,999,999.95 | | |
| 9 | Name only | Incomplete: rent, water, electricity, Wi-Fi, monthly fare | | |
| 10 | Dorm A with deposit empty | ₱6,000 | | |
| 11 | Dorm A with electricity as an estimate | ₱6,000 · estimate | | |
| 12 | Dorm A with only the deposit as an estimate | ₱6,000, with no estimate label | | |

## 5. Functional tests

| ID | Kind | Steps | Data | Expected | Actual | Result |
|---|---|---|---|---|---|---|
| F-01 | P | 1. Tap Add dorm. 2. Fill in all fields. 3. Save. 4. Read the Dorm page and the list. | Dorm A | The Dorm page opens. All values match. The dorm is in the list. | | |
| F-02 | B | 1. Save a dorm with only a name. 2. Repeat with the longest name. | "X"; a 100-character name | Both save. Costs and travel time show unknown. | | |
| F-03 | N | Try to save each name. | Empty; spaces only; 101 characters | The name cannot be saved. An error shows beside the field. | | |
| F-04 | P | 1. Set each bill to Amount, Included and Unknown in turn. 2. Save and check each time. 3. Look at the choices for rent, fare and deposit. | Water, electricity, Wi-Fi; amount 100 | Each choice is saved. Included adds ₱0. Rent, fare and deposit do not offer Included. | | |
| F-05 | B | 1. Leave one cost empty and save. 2. Repeat for all six costs. | Dorm A with one cost empty | The empty cost shows unknown, not ₱0. An empty deposit leaves the total complete. | | |
| F-06 | B | Save each value as rent. | 0; 0.01; 3,500; 999,999.99 | Each saves and shows the exact amount. | | |
| F-07 | N | Enter each value as rent, then Save. Paste it if the keypad blocks it. Try -1 in the other five costs too. | -1; -0.01; abc; 1.234; 1,00; 1,000,000 | An error shows beside the field. Nothing saves. | | |
| F-08 | B, N | Enter each travel time, then Save. | Valid: 0, 600. Invalid: -1, 601, 1.5, abc | Valid values save. Invalid values show an error and do not save. | | |
| F-09 | P | 1. Save Dorm A. 2. Edit the rent. 3. Save. | Rent 4,000 | The total changes to ₱6,500. Other values stay the same. | | |
| F-10 | N | 1. Edit Dorm A with a bad rent and Save. 2. Go back and choose Stay. 3. Go back and choose Leave. 4. Tap Delete, then cancel. | Rent -1 | The bad edit is not saved. Stay keeps the text. Leave discards it. Cancel keeps the dorm. | | |
| F-11 | P | 1. Add photos, notes and answers to Dorm A. 2. Save Dorm B. 3. Delete Dorm A and confirm. 4. Restart. 5. On Windows, close the app and view the database. | Dorms A and B | Dorm A is gone. Its costs, photos and answers are gone from the database. Dorm B is unchanged. | | |
| F-12 | P | 1. Mark electricity as an estimate. 2. Save. 3. Remove the mark and save. | Dorm A | The cost and total show "estimate". Both labels go away after step 3. | | |
| F-13 | P, B | Use the fare helper with each pair. | ₱60 × 22; × 0; × 31 | Monthly fare is ₱1,320; ₱0; ₱1,860. | | |
| F-14 | N | Use the helper with each pair, then try to save. | ₱60 × 32; ₱60 × -1; ₱50,000 × 31 | An error shows. No bad fare is saved. | | |
| F-15 | B | 1. Add 5 photos. 2. Try to add a sixth. On Android, use both camera and gallery. | 6 normal photos | Five photos save. The sixth is refused with a message. | | |
| F-16 | N, B | Try to add each file to a dorm with no photos. | PNG; JPG just under 20 MB; JPG over 20 MB; PDF | The PNG and smaller JPG save. The large JPG is refused. The PDF cannot be picked, or a message asks for JPG or PNG. | | |
| F-17 | P | 1. Open a photo. 2. Delete it. 3. Restart. | Dorm with 2 photos | The photo opens the right way up. The deleted photo stays gone. The other remains. | | |
| F-18 | B | 1. Save 2,000 characters. 2. Reopen the dorm. 3. Try to type one more. 4. Clear the notes and save. | 2,000 and 2,001 characters | All 2,000 are saved. One more cannot be entered. Empty notes save. | | |
| F-19 | P | 1. Open a new dorm. 2. Compare the items with FR-10. 3. Set items 1 and 6 to Yes and item 2 to No. 4. Restart. 5. Set item 1 back to Not checked. | Dorm A | All 10 items match and start as Not checked. The 3 answers remain. Item 1 can be reset. | | |
| F-20 | B | Read the count after answering 0, 7 and 10 items. Include both Yes and No. | Dorm A | It shows 0, 7 and 10 of 10 checked. | | |
| F-21 | P, N, B | Enter each row of the agreed totals in section 4. | 12 rows | Every total matches exactly. | | |
| F-22 | P | Add 3 dorms with different statuses. Read the Compare screen. | Dorms A, B, C | Name, total, travel time, deposit and status are correct for each. | | |
| F-23 | P | 1. Add 5 dorms. 2. Sort by cost. 3. Sort by travel time. | Dorms A to E | Cost: E, B, A, D, C. Travel: C, B, A, E, D. | | |
| F-24 | B | 1. Save Dorm B. 2. Save a copy named "Alpha". 3. Sort both ways. | Equal cost and travel time | Alpha comes before Dorm B both times. | | |
| F-25 | P | 1. Set Dorm A to Rejected. 2. Turn Hide rejected on. 3. Turn it off. | Dorms A and B | Dorm A disappears, then returns. Dorm B always shows. | | |
| F-26 | P | 1. Add a dorm. 2. Set each status in turn. 3. Restart after each. | New, Contacted, Visited, Rejected | It starts as New. Each status is saved. | | |
| F-27 | P | Open a fresh install. | No dorms | The screen says the app compares dorms already found and does not search for listings. Add dorm shows. | | |
| F-28 | P | 1. Go offline. 2. Open About. 3. Compare it with FR-19 and section 6 of the requirements. | Privacy notice list | Every notice point and data loss warning is there. Windows also shows the data folder and how to delete it. | | |
| F-29 | P | 1. Save 3 dorms with photos, notes, answers and statuses. 2. Close the app fully. 3. Reopen it. | Dorms A, B, C | Nothing is missing or changed. | | |
| F-30 | P | 1. On web, load once and wait for "Ready for offline use". 2. Turn off the network. 3. Reload or reopen. 4. Run F-01, F-09, F-11, F-15, F-17, F-18, F-19, F-23, F-26 and F-28. | Data from each case | All steps work offline. ₱ shows correctly. | | |
| F-31 | N | In the failing-save build, try to save a new dorm, an edit, notes, a status, an answer and a photo. Then try to delete a dorm. | Dorm A | Each shows an error. Typed text stays. A failed tap returns to its saved value. No data is lost. | | |
| F-32 | N | 1. Open the photo picker and cancel. 2. On Android, turn on "Don't keep activities". Take a photo and return. | One camera photo | Cancel adds nothing and causes no crash. The camera photo is recovered. | | |
| F-33 | P | Review all tools, packages and hosting with the developer. | Tool list and current plan limits | Every item is free for this use. Total cost is ₱0. | | |

## 6. Regression tests

| ID | Kind | Steps | Data | Expected | Actual | Result |
|---|---|---|---|---|---|---|
| R-01 | P, N | On every new build: 1. Ask for the `flutter test` result. 2. Run F-01, F-07, F-09, F-11, F-15, F-21, F-23 and F-29. | Data from each case | All cases still pass. | | |
| R-02 | P | 1. Install the previous build. 2. Save data. 3. Update without removing the app. On web, load the new version at the same address. | Dorms A, B, C with photos, notes and answers | All data remains. The new version opens. | | |
| R-03 | P, N | After each fix: 1. Repeat the failed case. 2. Run other cases for that requirement. 3. Run R-01. | Defect report | The defect is gone. Nothing else broke. | | |

## 7. Usability tests

| ID | Kind | Steps | Data | Expected | Actual | Result |
|---|---|---|---|---|---|---|
| U-01 | P | 1. Get consent from 5 students. 2. Give each an empty app and dorm cards without totals. 3. Start a timer. 4. Ask them to enter the dorms and name the cheapest per month. 5. Do not help. | Dorms A, B, D | At least 4 of 5 answer "Dorm B" within 10 minutes. | | |
| U-02 | B | 1. Set text size to 200%. 2. Open every screen, dialog and error. | Dorm A; 100-character name | All text can be read. All buttons can be reached. Nothing is cut off. | | |
| U-03 | N | 1. Cause one error in the form. 2. Ask a student to fix it without help. | Rent "abc" | The student finds the field and fixes it. | | |

For U-01, record only "Student 1" to "Student 5", the time, the answer and any problems. Do not record names. U-03 can follow U-01 with one student.

## 8. Performance tests

Use the loaded build on S2, S3 and S5. Run each case 3 times. Record all 3 times. The slowest must meet the target.

| ID | Kind | Steps | Data | Expected | Actual | Result |
|---|---|---|---|---|---|---|
| P-01 | B | 1. Go to a Dorm page. 2. Return to Compare. 3. Time until all visible values show. Also time it from a fresh app start. | 20 dorms, 5 photos each | Compare opens within 2 seconds. For a fresh start, record the time only, as NFR-4 does not clearly cover it. | | |
| P-02 | B | Change the sort. Time until the new order shows. | Same data; cost and travel time | Each sort finishes within 2 seconds. | | |

## 9. Security and privacy tests

| ID | Kind | Steps | Data | Expected | Actual | Result |
|---|---|---|---|---|---|---|
| S-01 | N | 1. Watch network traffic. 2. Use every feature. On web, use the browser's Network panel. | Dorm A with photo and notes | No user data is sent. Web loads only its own app files. Android and Windows send nothing. | | |
| S-02 | N | Inspect the merged manifest of the Android release build. | Release APK | There is no internet permission. | | |
| S-03 | N | 1. Confirm the original photo has GPS data. 2. Add it. 3. Ask the developer to help export the saved copy. 4. Inspect the copy. | GPS photo | The saved copy has no GPS data. The original is unchanged. | | |
| S-04 | N | On Android: 1. Check the release manifest. 2. Open the camera and cancel. 3. Add a dorm and a gallery photo. | Dorm A | There is no camera permission. The dorm and photo save. | | |
| S-05 | N | On Android: 1. Check that backup is off. 2. Check that the rules files exclude cloud backup and device transfer. 3. Save a dorm with a photo. 4. Run a backup, uninstall, reinstall and restore. | Release build, Dorm A | All settings are correct. No dorm data or photo returns. A refused backup is also a pass. | | |
| S-06 | N | 1. Save the data as a name and in notes. 2. Restart. 3. Check the device or browser logs. | `<b>Test</b>'; DROP TABLE dorms;--` | It shows as plain text. Other dorms remain. Logs hold no names, notes or costs. | | |
| S-07 | N | 1. Search the code repository and its history for keys and passwords. 2. Compare each download's SHA-256 checksum with the published one. | Repository; 1.0.0 downloads | No secrets are found. Checksums match. Do step 2 on day 15. | | |

If S-07 finds a secret, do not copy it into the report. Give only its location.

## 10. Compatibility tests

| ID | Kind | Steps | Data | Expected | Actual | Result |
|---|---|---|---|---|---|---|
| C-01 | P, N, B | On S1, S4 and S6: 1. Install or open the app. 2. Run all functional cases for Must requirements. | Data from each case | The app opens. All these cases pass. | | |
| C-02 | B | On web, open every screen at each width. | 360 px and 1920 px | All content can be read and used. Nothing is cut off. | | |
| C-03 | B | On web and Windows, view Compare at each width. Then use 840 px with large text. | 839 px and 840 px; Dorms A to E | 839 px shows cards. 840 px shows a table. Large text shows cards. | | |
| C-04 | N | On S3 and S4: 1. Open two tabs. 2. Save one dorm in each. 3. Reload both. | Dorm A in tab 1, Dorm B in tab 2 | Both dorms show in both tabs. No data is lost. | | |

## 11. Reporting a defect

Report each problem separately. Check first that it is not already reported. Use made-up data in screenshots, never real names, IDs or keys.

### Template

```text
Defect ID:          DEF-___
Title:              (what is wrong, and where)
Test case:
Requirement:
Build and setup:    (version, S1 to S6)
Steps to repeat:    1.
Test data:
Expected result:
Actual result:
How often:          (always / sometimes / once)
Evidence:           (screenshot or video)
Severity:
Priority:
Reported by, date:
Status:             New
```

### Severity: how bad is the harm?
The tester sets this.

| Severity | Meaning | Example |
|---|---|---|
| Critical | Data loss, private data leak, or the app cannot be used | Saved dorms disappear |
| High | A Must feature fails or gives a wrong answer | A total is wrong |
| Medium | A feature is partly broken, but there is another way | The Hide rejected switch does not work |
| Low | A small visual or wording problem | A label is misaligned |

### Priority: how soon must it be fixed?
The developer and project owner set this.

| Priority | Meaning |
|---|---|
| P1 | Fix now. Testing or release is blocked |
| P2 | Fix before 1.0.0 |
| P3 | Fix if time allows |
| P4 | Move to a later version |

Severity and priority can differ. A wrong app name on the first screen is Low severity, but may be P2.

**Status steps:** New → Accepted → Fixed → Retested → Closed. If the retest fails, set it to Reopened. A rejected or postponed defect needs a written reason.

## 12. When testing is finished

Release 1.0.0 only when:
- Every Must case has a result and passes on its required setups.
- No Critical or High defect is open.
- No P1 or P2 defect is open.
- R-01 passes on the final build.
- The project owner accepts any open Medium or Low defects in writing.
- Failed or unbuilt Should items are listed for the owner.

If time runs short, run cases in this order: F-21, F-29, F-11, F-30, S-01 to S-05, the other Must cases, then Should cases. This order does not permit skipping a Must case.

### Sign-off

| Role | Name | Decision | Date |
|---|---|---|---|
| Tester | | | |
| Developer | | | |
| Project owner | | | |

## 13. Assumptions to check

- The developer can supply the failing-save and loaded test builds before day 13.
- The tester can borrow devices for S1 to S6.
- Windows 11 and a newer Android version are enough to cover "or later".
- Two days are enough for all setups. If not, tell the project owner early, and start the Must cases as features are finished.
- User answers have not changed the cost formula. If they have, update section 4 first.