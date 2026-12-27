import 'package:material_ui/material_ui.dart';

import '../data/dorm_repository.dart';
import '../logic/dorm.dart';
import '../photos/photo_service.dart';
import '../platform/web_storage.dart';
import '../search/directory.dart';
import 'dialogs.dart';
import 'dorm_screen.dart';
import 'links.dart';

/// A dorm from the search list.
class ListedDormScreen extends StatefulWidget {
  const ListedDormScreen({
    super.key,
    required this.dorm,
    required this.distance,
    required this.repository,
    required this.photos,
    required this.dataDate,
  });

  final ListedDorm dorm;

  /// Such as "1.2 km from PUP". Null if there is no search point.
  final String? distance;
  final DormRepository repository;
  final PhotoService photos;
  final String dataDate;

  @override
  State<ListedDormScreen> createState() => _ListedDormScreenState();
}

class _ListedDormScreenState extends State<ListedDormScreen> {
  late final Stream<List<Dorm>> _saved = widget.repository.watchDorms();
  bool _saving = false;

  Future<void> _save() async {
    final dorm = widget.dorm;
    setState(() => _saving = true);
    try {
      await widget.repository.addDorm(
        DormDraft(
          name: String.fromCharCodes(dorm.name.runes.take(100)).trim(),
          listingId: dorm.id,
          notes: [
            if (dorm.address.isNotEmpty) 'Address: ${dorm.address}',
            if (dorm.phone.isNotEmpty) 'Phone: ${dorm.phone}',
          ].join('\n'),
        ),
      );
      askToKeepData();
      if (mounted) showMessage(context, 'Saved. Add its price in Saved.');
    } catch (_) {
      if (mounted) showMessage(context, 'Could not save. Try again.');
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  void _openSaved(int id) {
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => DormScreen(
          repository: widget.repository,
          photos: widget.photos,
          dormId: id,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final dorm = widget.dorm;
    final at = '${dorm.point.lat},${dorm.point.lon}';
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
      appBar: AppBar(title: const Text('Dorm')),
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
                    dorm.name,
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
                          line(
                            Icons.place_outlined,
                            dorm.address.isEmpty
                                ? 'No address listed. Use the map.'
                                : dorm.address,
                          ),
                          if (widget.distance case final distance?)
                            line(Icons.straighten, distance),
                          line(
                            Icons.payments_outlined,
                            'No price listed. Ask the dorm.',
                          ),
                          line(
                            Icons.phone_outlined,
                            dorm.phone.isEmpty
                                ? 'No phone number listed'
                                : dorm.phone,
                          ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 12),
                  StreamBuilder<List<Dorm>>(
                    stream: _saved,
                    builder: (context, snapshot) {
                      final saved = snapshot.data
                          ?.where((d) => d.listingId == dorm.id)
                          .firstOrNull;
                      if (saved != null) {
                        return FilledButton.tonalIcon(
                          key: const Key('open_saved'),
                          onPressed: () => _openSaved(saved.id),
                          icon: const Icon(Icons.bookmark),
                          label: const Text('Saved. Add price and notes'),
                        );
                      }
                      return FilledButton.icon(
                        key: const Key('save_listed'),
                        onPressed: _saving || !snapshot.hasData ? null : _save,
                        icon: const Icon(Icons.bookmark_add_outlined),
                        label: Text(_saving ? 'Saving...' : 'Save this dorm'),
                      );
                    },
                  ),
                  const SizedBox(height: 8),
                  if (dorm.phone.isNotEmpty)
                    button(
                      'call',
                      Icons.phone_outlined,
                      'Call',
                      'tel:${dorm.phone.replaceAll(RegExp('[^0-9+]'), '')}',
                    ),
                  button(
                    'directions',
                    Icons.directions_outlined,
                    'Directions in Google Maps',
                    'https://www.google.com/maps/dir/?api=1&destination=$at',
                  ),
                  if (dorm.link.isNotEmpty)
                    button(
                      'website',
                      Icons.open_in_new,
                      'Open ${Uri.tryParse(dorm.link)?.host ?? 'its page'}',
                      dorm.link,
                    ),
                  const SizedBox(height: 16),
                  Text('Before you pay', style: theme.textTheme.titleMedium),
                  const SizedBox(height: 4),
                  const Text(
                    'Visit first and meet the owner. Do not send a deposit for '
                    'a room you have not seen. Some dorms take only students '
                    'or staff of one school or company, so ask first.',
                  ),
                  const SizedBox(height: 16),
                  Text(
                    'From OpenStreetMap, downloaded ${widget.dataDate}. '
                    'Volunteers write it, so it can be wrong or old. '
                    'Dorm Finder has not checked this dorm.',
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
