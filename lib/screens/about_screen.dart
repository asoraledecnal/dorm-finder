import 'package:flutter/foundation.dart';
import 'package:material_ui/material_ui.dart';

import 'compare_screen.dart';

const appVersion = '0.9.1';

/// The privacy notice and data loss warnings (FR-19).
const aboutSections = [
  (
    'What this app does',
    'It compares dorms you have already found. It does not search for '
        'listings. Real monthly cost = rent + water + electricity + Wi-Fi + '
        'monthly fare. The deposit is separate.',
  ),
  (
    'What is stored',
    'Dorm details, photos, notes and checklists. Location data is removed '
        'from saved photos. Your original photos do not change.',
  ),
  (
    'Where it is stored',
    'Only on this device or in this browser. It does not sync to your other '
        'devices.',
  ),
  (
    'Who receives it',
    'Nobody receives it through this app. There is no account, no ads and no '
        'tracking.',
  ),
  (
    'You can lose this data',
    'It is lost if you lose the device, remove the app or clear the browser '
        'data. Android backup is off, so a new phone will not have it.',
  ),
  (
    'How to delete it',
    'Delete a dorm in the app. To delete everything, remove the app or clear '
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
  const AboutScreen({super.key});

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
                  const Text('Dorm Finder $appVersion'),
                  if (kIsWeb) const OfflineStatus(),
                  const SizedBox(height: 8),
                  OutlinedButton(
                    onPressed: () => showLicensePage(
                      context: context,
                      applicationName: 'Dorm Finder',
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
