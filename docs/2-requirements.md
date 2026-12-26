# Requirements and Plan: Dorm Finder

## 1. Summary
Dorm Finder helps one student compare dorms they have already found. It shows the real monthly cost of each dorm. It works offline and has no account.

**Real monthly cost = rent + water + electricity + Wi-Fi + monthly fare**

The deposit is a one-time cost, so it is shown separately.

**Priorities:** Must = needed for 1.0.0. Should = do if time allows; cut these first.

**Platforms:** Android, web and Windows desktop. Windows only is an assumption from the brief.

## 2. Functional requirements

### Feature 1: Add a dorm

| ID | Requirement | How to test | Priority |
|---|---|---|---|
| FR-1 | The user can add a dorm with name, rent, water, electricity, Wi-Fi, monthly fare, deposit and one-way travel time in minutes. Only the name is required. | Save a dorm with all fields, then one with only a name. Both appear in the list with the correct values. | Must |
| FR-2 | Water, electricity and Wi-Fi can each be an amount, "included in rent" (₱0) or "unknown". Rent, monthly fare and deposit can only be an amount or "unknown". An empty cost is saved as "unknown". An unknown deposit does not make the monthly total incomplete. | 1. Set water, electricity and Wi-Fi to each of the 3 options. Each is saved correctly, and "included" adds ₱0. 2. Check rent, fare and deposit. None offers "included in rent". 3. Leave each cost empty. It shows "unknown", not ₱0. 4. Fill in all monthly costs and leave the deposit empty. The deposit shows "unknown" and the monthly total is complete. | Must |
| FR-3 | The app rejects bad input. Amounts must be ₱0 to ₱999,999.99. Travel time must be a whole number from 0 to 600. | Enter -1, letters and 1,000,000 as amounts, and 601 as travel time. Each shows an error and does not save. | Must |
| FR-4 | The user can edit or delete a dorm. Delete asks for confirmation. It also removes the dorm's photos, notes and checklist. | Edit a rent and check the new total. Cancel a delete: nothing changes. Confirm it: the dorm and its stored photos are gone. | Must |
| FR-5 | The user can mark a cost as an estimate. | Mark electricity as an estimate. The cost and the total show "estimate". | Should |
| FR-6 | A helper works out monthly fare: daily round-trip fare × travel days per month. | Enter ₱60 and 22 days. Monthly fare becomes ₱1,320. | Should |

### Feature 2: Photos and notes

| ID | Requirement | How to test | Priority |
|---|---|---|---|
| FR-7 | The user can add up to 5 photos per dorm. Android uses the camera or gallery. Web and desktop use a file picker. | Add 5 photos on each platform. A sixth is refused with a message. | Must |
| FR-8 | The user can view and delete a photo. | Open a photo, then delete it. It is still gone after a restart. | Must |
| FR-9 | The user can write notes of up to 2,000 characters per dorm. | Save 2,000 characters and reopen the dorm. All the text is there. More cannot be entered. | Must |

### Feature 3: Checklist

| ID | Requirement | How to test | Priority |
|---|---|---|---|
| FR-10 | Each dorm has the 10 fixed items below. Each answer is Yes, No or Not checked. The default is Not checked. | Open a new dorm: all 10 say Not checked. Change 3, restart, and check they are saved. | Must |
| FR-11 | The dorm page shows how many items are checked. | Answer 7 items. It shows "7 of 10 checked". | Should |

**Safety**
1. Clear fire exit
2. Fire extinguisher or smoke alarm
3. Working door locks
4. Guard or CCTV
5. Well-lit street

**House rules**

6. Has a curfew
7. Visitors allowed
8. Cooking allowed
9. Laundry allowed
10. Minimum stay required

Details, such as the curfew time, go in the notes. The list is an assumption. Check it with user question 11.

### Feature 4: Compare

| ID | Requirement | How to test | Priority |
|---|---|---|---|
| FR-12 | The app calculates the real monthly cost with the formula in section 1. | Use the brief's examples. Dorm A = ₱6,000. Dorm B = ₱4,800. | Must |
| FR-13 | If any monthly cost is unknown, the total says "incomplete" and names the missing costs. | Set water to unknown. The total says "incomplete: water". | Must |
| FR-14 | The compare screen shows each dorm's name, real monthly cost, travel time, deposit and status. | Add 3 dorms. All 5 values are correct for each. | Must |
| FR-15 | The user can sort by cost or travel time, lowest first. Incomplete totals or unknown travel times go last in that sort. | Sort 3 complete dorms, 1 with an incomplete total and 1 with an unknown travel time, both ways. Check the order. | Must |
| FR-16 | The user can hide rejected dorms. | Turn the filter on and off. Rejected dorms disappear and return. | Should |

### Feature 5: Status

| ID | Requirement | How to test | Priority |
|---|---|---|---|
| FR-17 | Each dorm has one status: New, Contacted, Visited or Rejected. The default is New. The user can change it at any time. | Add a dorm: it says New. Set each status and restart after each. It is saved. | Must |

"New" is a small addition to the brief. A dorm needs a status before the student contacts anyone.

### App information

| ID | Requirement | How to test | Priority |
|---|---|---|---|
| FR-18 | When the list is empty, the first screen says the app compares dorms the user has found and does not search for listings. | Open a fresh install and read the message. | Must |
| FR-19 | An About screen has the privacy notice in section 6. It also warns that data does not sync, and is lost if the device is lost, the app is removed or browser data is cleared. | Open About offline. All these points are there. | Must |

## 3. Non-functional requirements

| ID | Requirement | How to test | Priority |
|---|---|---|---|
| NFR-1 | **Offline:** All Must features work with no internet. Web needs one online visit first. | Turn off the network. Run all Must feature tests on each platform. On web, load once, go offline, then reload. | Must |
| NFR-2 | **Saved data:** Saved data remains after a restart. | Save 3 dorms with photos, notes and checklists. Close and reopen. Nothing is missing. | Must |
| NFR-3 | **Correct totals:** Money is exact to the centavo. | At least 10 agreed cases pass, covering included, unknown, zero and decimal amounts. | Must |
| NFR-4 | **Speed:** With 20 dorms and 5 photos each, the compare screen opens and sorts within 2 seconds. | Time it on one mid-range Android phone, one laptop browser and one Windows PC. | Should |
| NFR-5 | **Ease of use:** At least 4 of 5 students can enter 3 dorms and name the cheapest within 10 minutes, without help. | Run the timed user test. | Must |
| NFR-6 | **Privacy:** The app sends no user data. It has no ads, analytics or account. | Watch network traffic while using every feature. Only web app files are loaded. The Android release has no internet permission. | Must |
| NFR-7 | **Photo privacy:** Saved photo copies have no GPS location data. | Add a photo with GPS data. Check the saved copy. | Must |
| NFR-8 | **Permissions:** Android asks for camera access only when needed. If refused, the rest of the app still works. | Refuse access, then add a dorm and a gallery photo. | Must |
| NFR-9 | **Storage failure:** If a save fails, the app shows an error and keeps the typed text on screen. | Force a storage error in a test build. | Must |
| NFR-10 | **Screen sizes and text:** All screens work from 360 px to 1920 px wide, and at 200% text size. | Check every screen at both widths and at 200% text. Nothing is cut off. | Should |
| NFR-11 | **Supported systems (assumed):** Android 10 or later, current Chrome and Edge, Windows 10 or later. | Install or open the app on each and run the Must feature tests. | Must |
| NFR-12 | **Cost:** Only free tools and services are used. | Review the tool list. The total cost is ₱0. | Must |
| NFR-13 | **No Android backup:** Android automatic backup and device transfer of app data are disabled. | 1. Check the backup and device transfer settings in the release build's manifest and any rules file it names. 2. Save a dorm with a photo. Run a backup, reinstall and restore. No dorm data or photos return. | Must |

## 4. Out of scope for version 1
- Public listings, dorm search, payments and accounts
- iOS, macOS and Linux
- Sync, cloud backup, export and import
- Landlord chat, shared lists and landlord users
- Maps, automatic fares and automatic travel times
- Custom checklist items, reminders and dorm scores
- Splitting the deposit over the stay
- Filipino language version
- App store release. Google Play charges a registration fee, which breaks the free-tools limit. Share the Android app as an APK file instead.

## 5. Schedule
This assumes one developer working 15 full working days. If the developer is part-time, the scope must be cut.

| Days | Work | Milestone |
|---|---|---|
| 1–2 | Ask users questions 6, 7, 8 and 13. Confirm platforms. Make simple screen designs. Test photo saving and offline use on all platforms. | **0.1.0:** Test app saves one photo on each platform |
| 3–5 | Add, edit and delete dorms. Cost formula. Saved data. Turn off Android backup. | **0.2.0:** FR-1 to FR-4, FR-12, FR-13; NFR-13 settings in place |
| 6–7 | Compare screen, sorting and status. | **0.3.0:** FR-14, FR-15, FR-17 |
| 8–10 | Photos, notes and checklist. | **0.4.0:** FR-7 to FR-10, NFR-7, NFR-8 |
| 11–12 | Information screens, error handling and platform fixes. Should items only if on time. | **0.5.0:** All Must features done, including FR-18, FR-19 and NFR-9; no new features after this |
| 13–14 | Full tests, including the NFR-13 restore test. 5-student test and bug fixes. | **0.9.0:** Release candidate |
| 15 | Final checks. Share the APK, web and Windows versions. | **1.0.0:** All Must requirements pass |

**Platform check, end of day 2:** If web or desktop fails the photo or offline test, ask the project owner to move it to version 1.1.0.

**If work runs late:** Cut Should features in this order: FR-16, FR-11, FR-6, FR-5. Then ask the owner about moving a platform. Do not cut testing.

**Start now:** Recruit the 5 test students in week 1.

## 6. Laws and data privacy
This is general guidance, not legal advice. Check the current text of each law before release.

| Law | What it means here |
|---|---|
| **RA 10173**, Data Privacy Act of 2012 | Notes and photos may hold personal data, such as a landlord's name, number or face. Personal and household use is likely exempt for the student. The developer receives no app data. We still follow its principles: be open, have a clear purpose and collect only what is needed. |
| **RA 9995**, Anti-Photo and Video Voyeurism Act | It bans taking or sharing private, intimate images without consent. The app tells users to ask before taking photos and to avoid photographing people. |
| **RA 9653**, Rent Control Act | It may limit deposit and advance rent for some units, including dorms. Coverage and price limits change. Version 1 gives no legal advice on this. |

**Privacy notice (FR-19) must say:**
- What is stored: dorm details, photos, notes and checklists.
- Where it is stored: only on this device or browser.
- Who receives it: nobody, through the app.
- How to delete it: delete the dorm, or remove the app or browser data.
- Good practice: ask before taking photos, avoid photographing people, and do not save IDs or other sensitive details.
- Protection: data is not separately encrypted. Anyone who can unlock the device may see it.
- Web only: the hosting service may log visits, such as IP addresses.

**Other privacy points:**
- NFR-13 keeps Android data on the device. The trade-off is that a lost phone means lost data. FR-19 warns about this.
- For the user test, get consent, use sample dorms, and record results without names.

## 7. Open questions

| Question | Used for now | Who decides |
|---|---|---|
| Must all three platforms ship in 1.0.0? | Yes, subject to the day 2 check | Project owner |
| Does "desktop" mean Windows only? | Yes | Project owner |
| How are bills charged? | One monthly amount per bill | Users, question 6 |
| How do students count fare? | One monthly amount, with an optional helper | Users, question 7 |
| Is advance rent also paid? | Write it in the notes | Users, question 8 |
| Is no sync acceptable? | Yes, with a clear warning | Users, question 13 |

Settle these by the end of day 2. Later changes to the cost formula or stored data may delay 1.0.0.