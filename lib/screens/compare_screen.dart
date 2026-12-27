import 'package:flutter/foundation.dart';
import 'package:material_ui/material_ui.dart';

import '../data/dorm_repository.dart';
import '../logic/dorm.dart';
import '../logic/monthly_cost.dart';
import '../logic/sort_dorms.dart';
import '../photos/photo_service.dart';
import '../platform/web_storage.dart';
import 'about_screen.dart';
import 'dialogs.dart';
import 'dorm_form_screen.dart';
import 'dorm_screen.dart';

const tableWidth = 840.0;

class CompareScreen extends StatefulWidget {
  const CompareScreen({
    super.key,
    required this.repository,
    required this.photos,
    required this.onSearch,
  });

  final DormRepository repository;
  final PhotoService photos;

  /// Opens the Search tab.
  final VoidCallback onSearch;

  @override
  State<CompareScreen> createState() => _CompareScreenState();
}

class _CompareScreenState extends State<CompareScreen> {
  late final Stream<List<Dorm>> _dorms = widget.repository.watchDorms();
  DormSort _sort = DormSort.cost;
  bool _hideRejected = false;

  @override
  void initState() {
    super.initState();
    _recoverPhoto();
  }

  Future<void> _recoverPhoto() async {
    try {
      final recovered = await widget.photos.recoverLostPhoto();
      if (recovered && mounted) {
        showMessage(context, 'Your last camera photo was saved to its dorm.');
      }
    } catch (_) {
      if (mounted) {
        showMessage(context, 'Your last camera photo could not be saved.');
      }
    }
  }

  Future<void> _addDorm() async {
    final id = await Navigator.of(context).push(
      MaterialPageRoute<int>(
        builder: (_) => DormFormScreen(repository: widget.repository),
      ),
    );
    if (id != null && mounted) _openDorm(id);
  }

  void _openDorm(int id) {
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
    return Scaffold(
      appBar: AppBar(
        title: const Text('Saved dorms'),
        actions: [
          IconButton(
            tooltip: 'About and privacy',
            icon: const Icon(Icons.info_outline),
            onPressed: () => Navigator.of(context).push(
              MaterialPageRoute<void>(builder: (_) => const AboutScreen()),
            ),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: _addDorm,
        icon: const Icon(Icons.add),
        label: const Text('Add dorm'),
      ),
      body: SafeArea(
        child: StreamBuilder<List<Dorm>>(
          stream: _dorms,
          builder: (context, snapshot) {
            if (snapshot.hasError) {
              return const _Message(
                'Could not load your dorms. Close the app and open it again.',
              );
            }
            final all = snapshot.data;
            if (all == null) {
              return const Center(child: CircularProgressIndicator());
            }
            if (all.isEmpty) {
              return _Message(
                'No saved dorms yet. Save one from Search, or add one you '
                'already know. Then compare the real monthly cost.',
                onSearch: widget.onSearch,
              );
            }
            final dorms = sortDorms(all, _sort, hideRejected: _hideRejected);
            return LayoutBuilder(
              builder: (context, constraints) {
                final largeText =
                    MediaQuery.textScalerOf(context).scale(10) > 13;
                final useTable =
                    constraints.maxWidth >= tableWidth && !largeText;
                return ListView(
                  padding: const EdgeInsets.fromLTRB(16, 8, 16, 120),
                  children: [
                    _controls(),
                    const SizedBox(height: 8),
                    if (dorms.isEmpty)
                      const Padding(
                        padding: EdgeInsets.all(24),
                        child: Text(
                          'All your dorms are rejected. Turn off '
                          '"Hide rejected" to see them.',
                          textAlign: TextAlign.center,
                        ),
                      )
                    else if (useTable)
                      _DormTable(dorms: dorms, onOpen: _openDorm)
                    else
                      for (final dorm in dorms)
                        _DormCard(dorm: dorm, onOpen: () => _openDorm(dorm.id)),
                  ],
                );
              },
            );
          },
        ),
      ),
    );
  }

  Widget _controls() {
    return Wrap(
      spacing: 8,
      runSpacing: 8,
      crossAxisAlignment: WrapCrossAlignment.center,
      children: [
        const Text('Lowest first:'),
        for (final sort in DormSort.values)
          ChoiceChip(
            key: Key('sort_${sort.name}'),
            label: Text(sort.label),
            selected: _sort == sort,
            onSelected: (_) => setState(() => _sort = sort),
          ),
        FilterChip(
          key: const Key('hide_rejected'),
          label: const Text('Hide rejected'),
          selected: _hideRejected,
          onSelected: (value) => setState(() => _hideRejected = value),
        ),
      ],
    );
  }
}

class _Message extends StatelessWidget {
  const _Message(this.text, {this.onSearch});

  final String text;
  final VoidCallback? onSearch;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(24, 24, 24, 120),
        child: Column(
          children: [
            Icon(
              Icons.home_work_outlined,
              size: 64,
              color: Theme.of(context).colorScheme.primary,
            ),
            const SizedBox(height: 16),
            Text(
              text,
              textAlign: TextAlign.center,
              style: Theme.of(context).textTheme.bodyLarge,
            ),
            if (onSearch != null) ...[
              const SizedBox(height: 16),
              FilledButton.icon(
                key: const Key('go_to_search'),
                onPressed: onSearch,
                icon: const Icon(Icons.search),
                label: const Text('Search for dorms'),
              ),
            ],
            if (kIsWeb) const OfflineStatus(),
          ],
        ),
      ),
    );
  }
}

class OfflineStatus extends StatelessWidget {
  const OfflineStatus({super.key});

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder<bool>(
      valueListenable: offlineReady,
      builder: (_, ready, _) => Padding(
        padding: const EdgeInsets.only(top: 16),
        child: Text(
          ready ? 'Ready for offline use' : 'Not ready for offline use yet',
          style: Theme.of(context).textTheme.bodySmall,
        ),
      ),
    );
  }
}

String _travelText(Dorm dorm) => dorm.travelMinutes == null
    ? 'Unknown'
    : '${dorm.travelMinutes} min one way';

class _DormCard extends StatelessWidget {
  const _DormCard({required this.dorm, required this.onOpen});

  final Dorm dorm;
  final VoidCallback onOpen;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Card(
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onOpen,
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(dorm.name, style: theme.textTheme.titleLarge),
              const SizedBox(height: 8),
              const Text('Real monthly cost'),
              Text(
                MonthlyCost.from(dorm.costs).label,
                style: theme.textTheme.titleLarge?.copyWith(
                  color: theme.colorScheme.primary,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 8),
              Text('Travel time: ${_travelText(dorm)}'),
              Text(
                'Deposit (one-time): '
                '${formatCost(dorm.costs[CostType.deposit])}',
              ),
              Text('Status: ${dorm.status.label}'),
            ],
          ),
        ),
      ),
    );
  }
}

class _DormTable extends StatelessWidget {
  const _DormTable({required this.dorms, required this.onOpen});

  final List<Dorm> dorms;
  final void Function(int id) onOpen;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    Widget cell(String text, [TextStyle? style]) => Padding(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 14),
      child: Text(text, style: style),
    );

    return Card(
      clipBehavior: Clip.antiAlias,
      child: Table(
        columnWidths: const {
          0: FlexColumnWidth(3),
          1: FlexColumnWidth(3),
          2: FlexColumnWidth(2),
          3: FlexColumnWidth(2),
          4: FlexColumnWidth(1.5),
        },
        defaultVerticalAlignment: TableCellVerticalAlignment.middle,
        children: [
          TableRow(
            decoration: BoxDecoration(
              color: theme.colorScheme.surfaceContainerHighest,
            ),
            children: [
              for (final title in [
                'Dorm',
                'Real monthly cost',
                'Travel time',
                'Deposit (one-time)',
                'Status',
              ])
                cell(title, theme.textTheme.titleSmall),
            ],
          ),
          for (final dorm in dorms)
            TableRow(
              children: [
                // The name is a button, so a keyboard can reach it.
                Align(
                  alignment: Alignment.centerLeft,
                  child: TextButton(
                    onPressed: () => onOpen(dorm.id),
                    child: Text(dorm.name),
                  ),
                ),
                for (final (text, style) in [
                  (
                    MonthlyCost.from(dorm.costs).label,
                    const TextStyle(fontWeight: FontWeight.bold),
                  ),
                  (_travelText(dorm), null),
                  (formatCost(dorm.costs[CostType.deposit]), null),
                  (dorm.status.label, null),
                ])
                  TableRowInkWell(
                    onTap: () => onOpen(dorm.id),
                    child: cell(text, style),
                  ),
              ],
            ),
        ],
      ),
    );
  }
}
