# Dorm & Internship Finder user guide

![The compare list, the form and a dorm page](images/phone.png)

## Install on Android

1. On the phone, open the [releases page](https://github.com/asoraledecnal/dorm-finder/releases) and download the APK file.
2. Open the file. Android asks you to allow installs from your browser or file app. Allow it, then tap **Install**.
3. Turn that permission off again after the install.

You need Android 7 or later. To check, open **Settings**, then **About phone**, then **Android version**.

If Android says **There was a problem parsing the package**, the phone may be older than Android 7, or the download may be
incomplete. Check the Android version, then download the file again.

**This is a test version.** It is signed with a test key. A later version signed with the final key cannot update it. You
would have to remove the test version first, and that deletes its data.

To check the download, compare its SHA-256 value with the one on the releases page: `sha256sum dorm-finder-0.12.0.apk`

## Use the website

Open https://asoraledecnal.github.io/dorm-finder/. The website and the Android app keep separate data.

The website also works offline. Wait until the first screen says **Ready for offline use**. That message is in
**About and privacy** (the **i** button). The map always needs internet.

## Find a dorm

1. On **Search**, type a school, OJT place, city or barangay. Short names such as `PUP`, `UPLB` or `MOA` work. Tap the right
   place in the list.
2. Or tap **Dorms near me** and allow location. The app names the town that it found. If your location is only
   approximate, the app says so. A computer has no GPS, so it can be wrong by many kilometers. Then type your city instead.
3. Choose a distance: 2, 5, 10 or 25 km. The nearest dorm comes first. Distances are straight lines, so the trip is longer.
   For a city, they start at its center.
4. Tap **Map** to see them on a map. Move the map and tap **Search this area** to look somewhere else. If pins cover each
   other, tap one to choose from a list.
5. Tap a dorm for its address, directions (in Google Maps, check that the starting point is right), and phone number if there is one.
6. Tap **Save this dorm**. Then open it in **Saved** to add its price, photos and notes.

If your OJT place is not in the list, search for its barangay or city.

**The list has no prices, and nobody has checked the dorms.** It comes from OpenStreetMap, which volunteers write. Call or
visit first. Never send a deposit for a room you have not seen.

## Find a company for an internship or OJT

1. On **Search**, tap **Internships**. Type a city, school or area, or tap **Companies near me**.
2. Or type it in one line, such as `IT company OJT in Makati` or `engineering internship near UPLB`.
3. Tap a field, such as **IT and telecom** or **Government**.
4. Tap a company for its address, directions, and phone number or website if there is one.
5. Tap **Find dorms near this company**.

You can also type `dorm near Accenture`.

### Track your applications

1. On a company page, tap **Save this company**. It starts as **To ask**.
2. Open **Saved**, then **Companies**, and tap it. Choose **Applied**, **Accepted** or **Rejected**. It saves when you tap it.
3. Write notes, such as the requirements and the date you applied, then tap **Save notes**.
4. If a company is not on the list, tap **Add company** in **Saved**.

**The list does not say who accepts OJT students.** Ask the company and your OJT coordinator. Never pay to get an OJT place.

## Add a dorm yourself

Open **Saved** first.

1. Tap **Add dorm** and enter a name. Only the name is required.
2. Enter the monthly costs. For each cost, choose one:
   - **Amount:** type the price, such as `3500` or `3,500.50`.
   - **Included in rent:** for water, electricity and Wi-Fi only. It adds ₱0.
   - **Unknown:** you do not know it yet. An empty amount also means unknown.
3. Tick **Estimate** if you are not sure of an amount.
4. For the fare, you can tap **Work it out from the daily fare**. Enter the fare for both ways and your travel days.
5. Tap **Save**. The dorm page opens.

## Read the total

**Real monthly cost = rent + water + electricity + Wi-Fi + monthly fare**

| You see | It means |
|---|---|
| ₱6,000 | All five monthly costs are known |
| ₱6,000 · estimate | At least one monthly cost is an estimate |
| Incomplete: water | The water cost is unknown, so there is no total yet |

The deposit is paid once, so it is never part of the monthly cost. Write advance rent in the notes.

## After a visit

- **Status:** New, Contacted, Visited or Rejected. It saves when you tap it.
- **Photos:** up to 5 for each dorm, 20 MB or less each, JPG or PNG. Tap a photo to zoom or delete it.
- **Notes:** up to 2,000 characters. Tap **Save notes**.
- **Checklist:** 10 items about safety and house rules. Each answer saves when you tap it.

## Compare

Sort by **Monthly cost** or **Travel time**, lowest first. Dorms with an unknown value go last. Turn on **Hide rejected**
to leave out rejected dorms. Wide screens show a table.

![The table on a wide screen](images/wide.png)

## Your data

- It stays on your device or in your browser. Nobody receives your saved dorms through the app.
- Your position is used on the device to sort the list, and is not saved. If you open the map, OpenStreetMap can see your IP
  address and the area shown. Links open other apps with their own rules.
- It is not backed up. You lose it if you lose the device, remove the app or clear the browser data.
- It is not separately encrypted, so use a screen lock.
- GPS and other hidden data are removed from saved photos. Your original photos do not change.
- Ask before you take photos. Avoid people and IDs.

## Problems

| Problem | What to do |
|---|---|
| The website stays blank | Wait 15 seconds, then reload. The first visit downloads about 14 MB |
| "This photo could not be read" | Choose a JPG or PNG. Some phones save HEIC, which does not work |
| No dorms near your school | Try a wider distance. The list is not complete, so also ask around |
| Location does not work | Turn on location, allow it for the app, or search for a place instead |
| The map is blank | The map needs internet. The list works without it |
| "Could not save" | Your text is still there. Free some storage and try again |
