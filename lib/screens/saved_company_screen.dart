import 'package:material_ui/material_ui.dart';

import '../data/dorm_repository.dart';
import '../logic/input_rules.dart';
import '../logic/saved_company.dart';
import '../search/directory.dart';
import 'dialogs.dart';
import 'links.dart';

/// Opens the dorm search around a company.
typedef FindDorms = void Function(GeoPoint point, String name);

/// A saved company, with the status of the application and notes.
class SavedCompanyScreen extends StatefulWidget {
  const SavedCompanyScreen({
    super.key,
    required this.repository,
    required this.companyId,
    required this.onFindDorms,
  });

  final DormRepository repository;
  final int companyId;
  final FindDorms onFindDorms;

  @override
  State<SavedCompanyScreen> createState() => _SavedCompanyScreenState();
}

class _SavedCompanyScreenState extends State<SavedCompanyScreen> {
  late final _companies = widget.repository.watchCompanies();
  final _notes = TextEditingController();

  /// The notes in the database. Null until the company is loaded.
  String? _savedNotes;
  bool _savingNotes = false;
  bool _deleting = false;

  bool get _notesChanged => _savedNotes != null && _notes.text != _savedNotes;

  @override
  void initState() {
    super.initState();
    _notes.addListener(() => setState(() {}));
  }

  @override
  void dispose() {
    _notes.dispose();
    super.dispose();
  }

  Future<void> _setStatus(ApplicationStatus status) async {
    try {
      await widget.repository.setCompanyStatus(widget.companyId, status);
    } catch (_) {
      if (mounted) showMessage(context, 'Could not save. Try again.');
    }
  }

  Future<void> _saveNotes() async {
    final text = _notes.text;
    setState(() => _savingNotes = true);
    try {
      await widget.repository.saveCompanyNotes(widget.companyId, text);
      if (!mounted) return;
      setState(() => _savedNotes = text);
      showMessage(context, 'Notes saved.');
    } catch (_) {
      if (mounted) {
        showMessage(
          context,
          'Could not save. Your text is still here. Try again.',
        );
      }
    } finally {
      if (mounted) setState(() => _savingNotes = false);
    }
  }

  Future<void> _delete(SavedCompany company) async {
    final yes = await confirm(
      context,
      title: 'Delete ${company.name}?',
      text: 'This also deletes its status and notes. You cannot undo this.',
      no: 'Keep',
      yes: 'Delete',
    );
    if (!yes || !mounted) return;
    setState(() => _deleting = true);
    try {
      await widget.repository.deleteCompany(company.id);
      if (mounted) Navigator.of(context).pop();
    } catch (_) {
      if (!mounted) return;
      setState(() => _deleting = false);
      showMessage(context, 'Could not delete. Try again.');
    }
  }

  Future<void> _confirmLeave() async {
    if (await confirmLeave(context) && mounted) Navigator.of(context).pop();
  }

  Future<void> _findDorms(SavedCompany company) async {
    if (_notesChanged && !await confirmLeave(context)) return;
    widget.onFindDorms(company.point!, company.name);
  }

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<List<SavedCompany>>(
      stream: _companies,
      builder: (context, snapshot) {
        final company = snapshot.data
            ?.where((c) => c.id == widget.companyId)
            .firstOrNull;
        if (company == null) {
          final loading =
              snapshot.connectionState == ConnectionState.waiting || _deleting;
          return Scaffold(
            appBar: AppBar(),
            body: Center(
              child: loading
                  ? const CircularProgressIndicator()
                  : Text(
                      snapshot.hasError
                          ? 'Could not load this company.'
                          : 'This company was deleted.',
                    ),
            ),
          );
        }
        if (_savedNotes == null) {
          _savedNotes = company.notes;
          // Changing the controller now would call setState during a build.
          WidgetsBinding.instance.addPostFrameCallback((_) {
            if (mounted && _notes.text.isEmpty) _notes.text = company.notes;
          });
        }
        return PopScope<Object?>(
          canPop: !_notesChanged || _deleting,
          onPopInvokedWithResult: (didPop, _) {
            if (!didPop) _confirmLeave();
          },
          child: Scaffold(
            appBar: AppBar(
              title: const Text('Saved company'),
              actions: [
                IconButton(
                  key: const Key('delete_company'),
                  tooltip: 'Delete company',
                  icon: const Icon(Icons.delete_outline),
                  onPressed: _deleting ? null : () => _delete(company),
                ),
              ],
            ),
            body: SafeArea(
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(16),
                child: Center(
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: 720),
                    child: _content(company),
                  ),
                ),
              ),
            ),
          ),
        );
      },
    );
  }

  Widget _content(SavedCompany company) {
    final theme = Theme.of(context);
    Widget button(String key, IconData icon, String text, String link) =>
        OutlinedButton.icon(
          key: Key(key),
          onPressed: () => openLink(context, link),
          icon: Icon(icon),
          label: Text(text),
        );
    final details = [
      ?company.field?.label,
      if (company.address.isNotEmpty) company.address,
      if (company.phone.isNotEmpty) company.phone,
    ];
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(
          company.name,
          style: theme.textTheme.headlineSmall?.copyWith(
            fontWeight: FontWeight.bold,
          ),
        ),
        for (final detail in details) Text(detail),
        const SizedBox(height: 16),
        Text('Status', style: theme.textTheme.titleMedium),
        const SizedBox(height: 8),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: [
            for (final status in ApplicationStatus.values)
              ChoiceChip(
                key: Key('company_${status.name}'),
                label: Text(status.label),
                selected: company.status == status,
                onSelected: (_) => _setStatus(status),
              ),
          ],
        ),
        const SizedBox(height: 16),
        Text('Notes', style: theme.textTheme.titleMedium),
        const SizedBox(height: 8),
        TextField(
          key: const Key('company_notes'),
          controller: _notes,
          enabled: !_savingNotes,
          minLines: 3,
          maxLines: 10,
          maxLength: maxNotesLength,
          decoration: const InputDecoration(
            hintText: 'Requirements, date you applied, who to ask...',
            border: OutlineInputBorder(),
          ),
        ),
        const SizedBox(height: 8),
        Align(
          alignment: Alignment.centerLeft,
          child: FilledButton(
            key: const Key('save_company_notes'),
            onPressed: _notesChanged && !_savingNotes ? _saveNotes : null,
            child: const Text('Save notes'),
          ),
        ),
        const SizedBox(height: 16),
        if (company.point case final point?) ...[
          FilledButton.tonalIcon(
            key: const Key('dorms_near_saved_company'),
            onPressed: () => _findDorms(company),
            icon: const Icon(Icons.cottage_outlined),
            label: const Text('Find dorms near this company'),
          ),
          button(
            'directions',
            Icons.directions_outlined,
            'Directions in Google Maps',
            'https://www.google.com/maps/dir/?api=1'
                '&destination=${point.lat},${point.lon}',
          ),
        ],
        if (company.phone.isNotEmpty)
          button(
            'call',
            Icons.phone_outlined,
            'Call',
            'tel:${company.phone.replaceAll(RegExp('[^0-9+]'), '')}',
          ),
        if (company.link.isNotEmpty)
          button(
            'website',
            Icons.open_in_new,
            'Open ${Uri.tryParse(company.link)?.host ?? 'its page'}',
            company.link,
          ),
        const SizedBox(height: 16),
        Text(
          'Never pay to get an OJT place.',
          style: theme.textTheme.bodySmall,
        ),
      ],
    );
  }
}
