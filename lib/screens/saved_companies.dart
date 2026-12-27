import 'package:material_ui/material_ui.dart';

import '../data/dorm_repository.dart';
import '../logic/input_rules.dart';
import '../logic/saved_company.dart';
import '../platform/web_storage.dart';
import 'dialogs.dart';
import 'page_layout.dart';

/// The list of saved companies in the Saved tab.
class SavedCompanies extends StatefulWidget {
  const SavedCompanies({
    super.key,
    required this.repository,
    required this.header,
    required this.onOpen,
    required this.onSearch,
  });

  final DormRepository repository;

  /// Shown above the list.
  final Widget header;
  final void Function(int id) onOpen;
  final VoidCallback onSearch;

  @override
  State<SavedCompanies> createState() => _SavedCompaniesState();
}

class _SavedCompaniesState extends State<SavedCompanies> {
  late final _companies = widget.repository.watchCompanies();

  /// Null shows all.
  ApplicationStatus? _status;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return StreamBuilder<List<SavedCompany>>(
      stream: _companies,
      builder: (context, snapshot) {
        final all = snapshot.data;
        final shown = [
          for (final company in all ?? const <SavedCompany>[])
            if (_status == null || company.status == _status) company,
        ];
        return ListView(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 120),
          children: [
            widget.header,
            if (snapshot.hasError)
              const Text(
                'Could not load your companies. Close the app and open it '
                'again.',
              )
            else if (all == null)
              const Center(child: CircularProgressIndicator())
            else if (all.isEmpty) ...[
              const SizedBox(height: 32),
              Icon(
                Icons.work_outline,
                size: 64,
                color: theme.colorScheme.primary,
              ),
              const SizedBox(height: 16),
              Text(
                'No saved companies yet. Save one from Search, or add one you '
                'already know. Then keep track of your applications.',
                textAlign: TextAlign.center,
                style: theme.textTheme.bodyLarge,
              ),
              const SizedBox(height: 16),
              Center(
                child: FilledButton.icon(
                  key: const Key('go_to_company_search'),
                  onPressed: widget.onSearch,
                  icon: const Icon(Icons.search),
                  label: const Text('Search for companies'),
                ),
              ),
            ] else ...[
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  for (final status in [null, ...ApplicationStatus.values])
                    ChoiceChip(
                      key: Key('show_${status?.name ?? 'all'}'),
                      label: Text(
                        '${status?.label ?? 'All'} '
                        '(${all.where((c) => status == null || c.status == status).length})',
                      ),
                      showCheckmark: false,
                      selected: _status == status,
                      onSelected: (_) => setState(() => _status = status),
                    ),
                ],
              ),
              const SizedBox(height: 8),
              if (shown.isEmpty)
                const Padding(
                  padding: EdgeInsets.all(24),
                  child: Text(
                    'No companies with this status.',
                    textAlign: TextAlign.center,
                  ),
                ),
              CardGrid(
                cards: [
                  for (final company in shown)
                    Card(
                      clipBehavior: Clip.antiAlias,
                      child: InkWell(
                        onTap: () => widget.onOpen(company.id),
                        child: Padding(
                          padding: const EdgeInsets.all(16),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.stretch,
                            children: [
                              Text(
                                company.name,
                                style: theme.textTheme.titleMedium?.copyWith(
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                              if (company.field case final field?)
                                Text(field.label),
                              if (company.address.isNotEmpty)
                                Text(company.address),
                              const SizedBox(height: 4),
                              Text(
                                'Status: ${company.status.label}',
                                style: TextStyle(
                                  color: theme.colorScheme.primary,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                ],
              ),
            ],
          ],
        );
      },
    );
  }
}

/// Asks for a company that is not on the search list. Returns its ID.
Future<int?> addCompanyDialog(
  BuildContext context,
  DormRepository repository,
) => showDialog<int>(
  context: context,
  builder: (_) => _AddCompanyDialog(repository),
);

class _AddCompanyDialog extends StatefulWidget {
  const _AddCompanyDialog(this.repository);

  final DormRepository repository;

  @override
  State<_AddCompanyDialog> createState() => _AddCompanyDialogState();
}

class _AddCompanyDialogState extends State<_AddCompanyDialog> {
  final _name = TextEditingController();
  final _address = TextEditingController();
  String? _error;
  bool _saving = false;

  @override
  void dispose() {
    _name.dispose();
    _address.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    final name = _name.text.trim();
    if (name.isEmpty || name.length > maxNameLength) {
      setState(
        () => _error = name.isEmpty
            ? 'Enter the company name.'
            : 'Use $maxNameLength characters or fewer.',
      );
      return;
    }
    setState(() {
      _error = null;
      _saving = true;
    });
    try {
      final id = await widget.repository.addCompany(
        name,
        address: _address.text.trim(),
      );
      askToKeepData();
      if (mounted) Navigator.of(context).pop(id);
    } catch (_) {
      if (!mounted) return;
      setState(() => _saving = false);
      showMessage(context, 'Could not save. Try again.');
    }
  }

  @override
  Widget build(BuildContext context) => AlertDialog(
    scrollable: true,
    title: const Text('Add company'),
    content: Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        TextField(
          key: const Key('company_name'),
          controller: _name,
          autofocus: true,
          textCapitalization: TextCapitalization.words,
          decoration: InputDecoration(
            labelText: 'Company name',
            errorText: _error,
          ),
        ),
        const SizedBox(height: 12),
        TextField(
          key: const Key('company_address'),
          controller: _address,
          maxLength: 200,
          decoration: const InputDecoration(
            labelText: 'Address (optional)',
            counterText: '',
          ),
        ),
      ],
    ),
    actions: [
      TextButton(
        onPressed: _saving ? null : () => Navigator.of(context).pop(),
        child: const Text('Cancel'),
      ),
      TextButton(
        key: const Key('save_company'),
        onPressed: _saving ? null : _save,
        child: const Text('Save'),
      ),
    ],
  );
}
