import 'package:material_ui/material_ui.dart';

import '../search/directory.dart';
import 'links.dart';

/// Such as "12 dorms within 5 km".
String dormCountText(int dorms, double radiusKm) {
  final count = switch (dorms) {
    0 => 'No dorms',
    1 => '1 dorm',
    _ => '$dorms dorms',
  };
  return '$count within ${radiusKm.toStringAsFixed(0)} km';
}

/// A company from the search list.
class CompanyScreen extends StatelessWidget {
  const CompanyScreen({
    super.key,
    required this.company,
    required this.distance,
    required this.dormCount,
    required this.radiusKm,
    required this.dataDate,
    required this.onFindDorms,
  });

  final Company company;

  /// Such as "1.2 km from Makati".
  final String distance;
  final int dormCount;
  final double radiusKm;
  final String dataDate;
  final VoidCallback onFindDorms;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final at = '${company.point.lat},${company.point.lon}';
    Widget line(IconData icon, String text) => Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, color: theme.colorScheme.primary),
          const SizedBox(width: 12),
          Expanded(child: Text(text)),
        ],
      ),
    );
    Widget button(String key, IconData icon, String text, String link) =>
        OutlinedButton.icon(
          key: Key(key),
          onPressed: () => openLink(context, link),
          icon: Icon(icon),
          label: Text(text),
        );
    return Scaffold(
      appBar: AppBar(title: const Text('Company')),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(16),
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 720),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Text(
                    company.name,
                    style: theme.textTheme.headlineSmall?.copyWith(
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Card(
                    child: Padding(
                      padding: const EdgeInsets.all(16),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          line(Icons.work_outline, company.field.label),
                          line(
                            Icons.place_outlined,
                            company.address.isEmpty
                                ? 'No address listed. Use the map.'
                                : company.address,
                          ),
                          line(Icons.straighten, distance),
                          line(
                            Icons.school_outlined,
                            'OJT: not known. Ask the company.',
                          ),
                          line(
                            Icons.phone_outlined,
                            company.phone.isEmpty
                                ? 'No phone number listed'
                                : company.phone,
                          ),
                          line(
                            Icons.cottage_outlined,
                            dormCountText(dormCount, radiusKm),
                          ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 12),
                  FilledButton.icon(
                    key: const Key('dorms_near_company'),
                    onPressed: onFindDorms,
                    icon: const Icon(Icons.cottage_outlined),
                    label: const Text('Find dorms near this company'),
                  ),
                  const SizedBox(height: 8),
                  if (company.phone.isNotEmpty)
                    button(
                      'call',
                      Icons.phone_outlined,
                      'Call',
                      'tel:${company.phone.replaceAll(RegExp('[^0-9+]'), '')}',
                    ),
                  button(
                    'directions',
                    Icons.directions_outlined,
                    'Directions in Google Maps',
                    'https://www.google.com/maps/dir/?api=1&destination=$at',
                  ),
                  if (company.link.isNotEmpty)
                    button(
                      'website',
                      Icons.open_in_new,
                      'Open ${Uri.tryParse(company.link)?.host ?? 'its page'}',
                      company.link,
                    ),
                  const SizedBox(height: 16),
                  Text('Before you apply', style: theme.textTheme.titleMedium),
                  const SizedBox(height: 4),
                  const Text(
                    'Ask your OJT coordinator if the school accepts this '
                    'company. Never pay to get an OJT place.',
                  ),
                  const SizedBox(height: 16),
                  Text(
                    'From OpenStreetMap, downloaded $dataDate. Volunteers '
                    'write it, so the company may have moved or closed. '
                    'This app has not checked it.',
                    style: theme.textTheme.bodySmall,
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
