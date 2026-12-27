# Test sheet: version 0.12.0

This follows the Testing step of the [n8n workflow](https://github.com/asoraledecnal/n8n-app-lifecycle), but no workflow and no
paid API ran. Claude Code ran part A on December 27, 2026. Cases A-01 to A-13 were
run on 0.11.0, and their automated tests again on 0.12.0. A person must run part B on a real phone.

**Kind:** P = positive, N = negative, B = boundary. **Result:** Pass, Fail, Blocked, or blank if not run.

## New requirements

| ID | Requirement | Test cases |
|---|---|---|
| FR-20 | Search companies for an internship or OJT near a place | A-01, A-02, A-03, B-02 |
| FR-21 | Filter companies by field | A-02, A-04, B-03 |
| FR-22 | Understand searches such as "IT company OJT in Makati" | A-01, A-05, A-06, B-02 |
| FR-23 | Find dorms near a company | A-07, A-08, B-04 |
| FR-24 | Never claim that a company accepts OJT students | A-09 |
| FR-25 | Company search works offline. The map needs internet | A-10, B-07 |
| FR-26 | Save a company, or add one by hand | A-15, A-17, B-12, B-14 |
| FR-27 | Track its status and notes | A-16, A-18, A-19, B-13 |

## Part A: run by Claude Code

"Automated" means `flutter test`. "Browser" means desktop Chrome at phone size, on a local copy of the website.

| ID | Kind | Steps and data | Expected | Actual | How | Result |
|---|---|---|---|---|---|---|
| A-01 | P | Type `IT company OJT in Makati`, tap Makati | IT companies near Makati, nearest first | 42 companies within 5 km. China Mobile is first, 100 m away | Browser | Pass |
| A-02 | P | Tap **All fields**, then a field with no company | All companies, then a clear message | As expected | Automated | Pass |
| A-03 | P | Tap **Internships**, then **Companies near me**, with a test position in Makati | Companies near that position | 746 companies within 5 km | Browser | Pass |
| A-04 | B | Look at every company in the field and distance results | None outside the field or 5 km | None | Automated | Pass |
| A-05 | N | Type `it company` with no place | The app asks for a place | "Where? Add a city, school or area" | Automated | Pass |
| A-06 | N | Type `ojt zzzz` | "No match" message | As expected | Automated | Pass |
| A-07 | P | Open a company, tap **Find dorms near this company** | Dorms near it, nearest first | China Mobile: 30 dorms within 5 km. The first is 900 m away | Browser | Pass |
| A-08 | P | Type `dorm malapit sa accenture`, choose one | Dorms near that office | Accenture in Cebu City: 44 dorms within 5 km | Browser | Pass |
| A-09 | P | Open a company page | "OJT: not known. Ask the company." | As expected | Automated, browser | Pass |
| A-10 | P | Search without opening the map, and look at the network requests | Only the app's own address | Only the app's own address | Browser | Pass |
| A-11 | P | Open the map with 746 companies | Nearest 150 pins, and a note that says so | As expected. The pins are crowded | Browser | Pass |
| A-12 | N | Check the data for barangay halls, cell sites and offices named after a lawyer | None | None | Automated | Pass |
| A-13 | B | Company screens at 360 px wide, 200% text, light and dark | No overflow, readable, large enough to tap | As expected | Automated | Pass |
| A-14 | P | Run all tests | All pass | 131 of 131 pass, old and new | Automated | Pass |
| A-15 | P | Save China Mobile from the search, then reload | It is in **Saved**, **Companies** | As expected | Browser | Pass |
| A-16 | P | Set it to **Applied**, save the note `Sent CV`, reload | The status and note are still there | As expected | Browser | Pass |
| A-17 | N | Add a company with no name, then with 101 characters | A clear message, and nothing is saved | As expected | Automated | Pass |
| A-18 | N | Leave with unsaved notes | The app asks first | As expected | Automated | Pass |
| A-19 | N | Make every save fail | A message, and the typed text stays | As expected | Automated | Pass |
| A-20 | P | Open a database from 0.11 with a saved dorm | The dorm is still there, and a company can be saved | As expected | Automated | Pass |

### Defects found and fixed

| ID | Severity | Defect | Status |
|---|---|---|---|
| D-01 | High | Cell sites, towers and parking were listed as companies | Fixed. 237 entries removed |
| D-02 | Medium | Names with Chinese letters showed empty boxes | Fixed, and tested on all names |

### Known limits

- The data does not say who accepts OJT students. Some companies may have moved or closed.
- Many entries are small branches or government offices. The field comes from a map tag or the name, so some are wrong.

## Part B: for a person, on a real phone

Phone: ____________  Android version: ____________  Tester: the app owner  Date: December 27, 2026

The results below are what the tester reported after using the Android app. A blank result was not run in full.

| ID | Kind | Steps and data | Expected | Actual | Result |
|---|---|---|---|---|---|
| B-01 | P | Install the 0.12.0 APK over the older version | It opens. Saved dorms are still there | Reported OK | Pass |
| B-02 | P | Type your course and city, such as `IT company OJT in Quezon City`. Tap the city | Companies in that field, nearest first | | |
| B-03 | P | Tap two other fields | The list changes each time | | |
| B-04 | P | Open a company, then tap **Find dorms near this company** | Dorms near it | | |
| B-05 | P | Tap **Internships**, then **Companies near me**. Allow location | Companies that are really near you | GPS reported OK. The company list was not reported | |
| B-06 | N | Refuse location, then search for a city | A clear message, and the search still works | | |
| B-07 | P | Turn on airplane mode, close the app, open it and search | The search works. Only the map does not load | | |
| B-08 | P | Open the map, move it, tap **Search this area** | Results for the new area | The map loads, reported OK. **Search this area** was not reported | |
| B-09 | P | Tap **Directions** and, if shown, **Call** | The map or phone app opens | | |
| B-10 | P | Choose 5 companies that you know | They exist, and the place is right | | |
| B-11 | P | Scroll the list and the map for one minute | No freeze or crash | | |
| B-12 | P | Save a company, close the app, open it again | It is in **Saved**, **Companies** | Reported OK | Pass |
| B-13 | P | Set it to **Applied** and save a note | Both are still there after a restart of the phone | Reported OK | Pass |
| B-14 | P | Tap **Add company** and add one you know | It is in the list | | |

**Release decision:** 0.12.0 is a test version. It is not ready for 1.0.0 until part B passes.
