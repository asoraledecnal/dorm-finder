# Dorm Finder user guide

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

To check the download, compare its SHA-256 value with the one on the releases page: `sha256sum dorm-finder-0.9.1.apk`

## Use the website

Open https://asoraledecnal.github.io/dorm-finder/. The website and the Android app keep separate data.

The website also works offline. Wait until the first screen says **Ready for offline use**. That message shows while the
list is empty, and always in **About and privacy** (the **i** button).

## Add a dorm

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

- It stays on your device or in your browser. Nobody receives it through the app.
- It is not backed up. You lose it if you lose the device, remove the app or clear the browser data.
- It is not separately encrypted, so use a screen lock.
- GPS and other hidden data are removed from saved photos. Your original photos do not change.
- Ask before you take photos. Avoid people and IDs.

## Problems

| Problem | What to do |
|---|---|
| The website stays blank | Wait 15 seconds, then reload. The first visit downloads about 14 MB |
| "This photo could not be read" | Choose a JPG or PNG. Some phones save HEIC, which does not work |
| "Could not save" | Your text is still there. Free some storage and try again |
