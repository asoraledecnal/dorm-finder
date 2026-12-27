import 'package:material_ui/material_ui.dart';

import '../data/dorm_repository.dart';
import '../logic/saved_company.dart';
import '../platform/web_storage.dart';
import '../search/directory.dart';
import 'dialogs.dart';
import 'links.dart';
import 'saved_company_screen.dart';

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
class CompanyScreen extends StatefulWidget {
  const CompanyScreen({
    super.key,
    required this.company,
    required this.distance,
    required this.dormCount,
    required this.radiusKm,
    required this.dataDate,
    required this.repository,
    required this.onFindDorms,
  });

  final Company company;

  /// Such as "1.2 km from Makati".
  final String distance;
  final int dormCount;
  final double radiusKm;
  final String dataDate;
  final DormRepository repository;
  final FindDorms onFindDorms;

  @override
  State<CompanyScreen> createState() => _CompanyScreenState();
}

class _CompanyScreenState extends State<CompanyScreen> {
  late final _saved = widget.repository.watchCompanies();
  bool _saving = false;

  Future<void> _save() async {
    setState(() => _saving = true);
    try {
      await widget.repository.saveCompany(widget.company);
      askToKeepData();
      if (mounted) showMessage(context, 'Saved. Set its status in Saved.');
    } catch (_) {
      if (mounted) showMessage(context, 'Could not save. Try again.');
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  void _openSaved(int id) => Navigator.of(context).push(
    MaterialPageRoute<void>(
      builder: (_) => SavedCompanyScreen(
        repository: widget.repository,
        companyId: id,
        onFindDorms: widget.onFindDorms,
      ),
    ),
  );

  @override
  Widget build(BuildContext context) {
    final company = widget.company;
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
                          line(Icons.straighten, widget.distance),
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
                            dormCountText(widget.dormCount, widget.radiusKm),
                          ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 12),
                  StreamBuilder<List<SavedCompany>>(
                    stream: _saved,
                    builder: (context, snapshot) {
                      final saved = snapshot.data
                          ?.where((c) => c.listingId == company.id)
                          .firstOrNull;
                      if (saved != null) {
                        return FilledButton.tonalIcon(
                          key: const Key('open_saved_company'),
                          onPressed: () => _openSaved(saved.id),
                          icon: const Icon(Icons.bookmark),
                          label: Text('Saved. Status: ${saved.status.label}'),
                        );
                      }
                      return FilledButton.icon(
                        key: const Key('save_listed_company'),
                        onPressed: _saving || !snapshot.hasData ? null : _save,
                        icon: const Icon(Icons.bookmark_add_outlined),
                        label: Text(
                          _saving ? 'Saving...' : 'Save this company',
                        ),
                      );
                    },
                  ),
                  const SizedBox(height: 8),
                  FilledButton.tonalIcon(
                    key: const Key('dorms_near_company'),
                    onPressed: () =>
                        widget.onFindDorms(company.point, company.name),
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
                    'From OpenStreetMap, downloaded ${widget.dataDate}. Volunteers '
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
