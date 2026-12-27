import 'package:flutter/foundation.dart';
import 'package:material_ui/material_ui.dart';

import 'city_photos.dart';

import 'compare_screen.dart';

const appVersion = '0.13.0';

/// The privacy notice and data loss warnings (FR-19).
const aboutSections = [
  (
    'What this app does',
    'It finds dorms near a school, workplace or area, finds companies to '
        'ask about OJT, and compares the dorms you save. Real monthly cost = rent + water + electricity + Wi-Fi + '
        'monthly fare. The deposit is separate.',
  ),
  (
    'Where the lists come from',
    'OpenStreetMap, a map that volunteers write. © OpenStreetMap '
        'contributors, under the Open Database License (ODbL). It has no '
        'prices, and does not say which companies accept OJT students. Many '
        'dorms and companies are missing, and some entries can be wrong or '
        'old. This app does not check or recommend any of them.',
  ),
  (
    'Your location',
    'The app reads it only when you tap "Dorms near me" or "Companies near me". It is used on this '
        'device to sort the list, and the position is not saved. Your phone or '
        'browser finds the position, and its maker may receive data for that. '
        'If you then open the map, the map server can tell which area you '
        'look at.',
  ),
  (
    'What is stored',
    'Dorm details, photos, notes and checklists, and the companies you save '
        'with their status and notes. Location data is removed '
        'from saved photos. Your original photos do not change. Map pictures '
        'you have seen are kept for a while so they load faster. They can '
        'show which area you looked at. Clear the app cache or browser cache '
        'to remove them.',
  ),
  (
    'Where it is stored',
    'Only on this device or in this browser. It does not sync to your other '
        'devices.',
  ),
  (
    'Who receives it',
    'Nobody receives your saved dorms and companies through this app. There is no account, '
        'no ads and no tracking. The search works on this device. The map '
        'loads its pictures from OpenStreetMap, which sees your IP address '
        'and the area shown. Links open other apps with their own rules.',
  ),
  (
    'You can lose this data',
    'It is lost if you lose the device, remove the app or clear the browser '
        'data. Android backup is off, so a new phone will not have it.',
  ),
  (
    'How to delete it',
    'Delete a dorm or company in the app. To delete everything, remove the app or clear '
        'the browser data for this site.',
  ),
  (
    'Good practice',
    'Ask before you take photos. Avoid photographing people. Do not save IDs '
        'or other sensitive details.',
  ),
  (
    'Protection',
    'The data is not separately encrypted. Anyone who can unlock this device '
        'may see it. Use a screen lock.',
  ),
  (
    'Web version only',
    'The website host may log visits, such as IP addresses. It does not '
        'receive your dorm data.',
  ),
];

class AboutScreen extends StatelessWidget {
  const AboutScreen({super.key, this.dataDate});

  /// The day the dorm list was downloaded.
  final String? dataDate;

  @override
  Widget build(BuildContext context) {
    final titleStyle = Theme.of(context).textTheme.titleMedium;
    return Scaffold(
      appBar: AppBar(title: const Text('About and privacy')),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(16),
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 720),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  for (final (title, text) in aboutSections) ...[
                    Text(title, style: titleStyle),
                    const SizedBox(height: 4),
                    Text(text),
                    const SizedBox(height: 16),
                  ],
                  const Text(
                    'Dorm & Internship Finder $appVersion (test version)',
                  ),
                  if (dataDate != null) Text('Dorm list from $dataDate'),
                  if (kIsWeb) const OfflineStatus(),
                  const SizedBox(height: 8),
                  OutlinedButton(
                    key: const Key('photo_credits'),
                    onPressed: () => Navigator.of(context).push(
                      MaterialPageRoute<void>(
                        builder: (_) => const PhotoCreditsScreen(),
                      ),
                    ),
                    child: const Text('Photo credits'),
                  ),
                  const SizedBox(height: 8),
                  OutlinedButton(
                    onPressed: () => showLicensePage(
                      context: context,
                      applicationName: 'Dorm & Internship Finder',
                      applicationVersion: appVersion,
                    ),
                    child: const Text('Open-source licences'),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
