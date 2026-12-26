import 'package:material_ui/material_ui.dart';

import '../data/dorm_repository.dart';
import '../logic/checklist.dart';
import '../logic/dorm.dart';
import '../logic/input_rules.dart';
import '../logic/monthly_cost.dart';
import '../photos/clean_photo.dart';
import '../photos/photo_service.dart';
import 'dialogs.dart';
import 'dorm_form_screen.dart';
import 'photo_screen.dart';

const _notSaved = 'Could not save. Try again.';

class DormScreen extends StatefulWidget {
  const DormScreen({
    super.key,
    required this.repository,
    required this.photos,
    required this.dormId,
  });

  final DormRepository repository;
  final PhotoService photos;
  final int dormId;

  @override
  State<DormScreen> createState() => _DormScreenState();
}

class _DormScreenState extends State<DormScreen> {
  late final _dorm = widget.repository.watchDorm(widget.dormId);
  late final _answers = widget.repository.watchAnswers(widget.dormId);
  late final _photos = widget.repository.watchPhotos(widget.dormId);

  final _notes = TextEditingController();

  /// The notes in the database. Null until the dorm is loaded.
  String? _savedNotes;
  bool _savingNotes = false;
  bool _addingPhoto = false;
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

  Future<void> _try(Future<void> Function() save) async {
    try {
      await save();
    } catch (_) {
      // Do not log the error. It could contain the user's data.
      if (mounted) showMessage(context, _notSaved);
    }
  }

  Future<void> _saveNotes() async {
    final text = _notes.text;
    setState(() => _savingNotes = true);
    try {
      await widget.repository.saveNotes(widget.dormId, text);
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

  Future<void> _addPhoto({required bool camera}) async {
    setState(() => _addingPhoto = true);
    String? message;
    try {
      await widget.photos.add(widget.dormId, camera: camera);
    } on PhotoException catch (error) {
      message = error.message;
    } on PhotoLimitException {
      message = 'This dorm already has $maxPhotos photos.';
    } catch (_) {
      message = 'Could not add the photo. Try again.';
    }
    if (!mounted) return;
    setState(() => _addingPhoto = false);
    if (message != null) showMessage(context, message);
  }

  void _edit(Dorm dorm) {
    Navigator.of(context).push(
      MaterialPageRoute<int>(
        builder: (_) =>
            DormFormScreen(repository: widget.repository, dorm: dorm),
      ),
    );
  }

  Future<void> _delete(Dorm dorm) async {
    final yes = await confirm(
      context,
      title: 'Delete ${dorm.name}?',
      text:
          'This also deletes its photos, notes and checklist. '
          'You cannot undo this.',
      no: 'Keep',
      yes: 'Delete',
    );
    if (!yes || !mounted) return;
    setState(() => _deleting = true);
    try {
      await widget.repository.deleteDorm(dorm.id);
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

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<Dorm?>(
      stream: _dorm,
      builder: (context, snapshot) {
        final dorm = snapshot.data;
        if (dorm == null) {
          final loading =
              snapshot.connectionState == ConnectionState.waiting || _deleting;
          return Scaffold(
            appBar: AppBar(),
            body: Center(
              child: loading
                  ? const CircularProgressIndicator()
                  : Text(
                      snapshot.hasError
                          ? 'Could not load this dorm.'
                          : 'This dorm was deleted.',
                    ),
            ),
          );
        }
        if (_savedNotes == null) {
          _savedNotes = dorm.notes;
          // Changing the controller now would call setState during a build.
          WidgetsBinding.instance.addPostFrameCallback((_) {
            if (mounted && _notes.text.isEmpty) _notes.text = dorm.notes;
          });
        }
        return PopScope<Object?>(
          canPop: !_notesChanged || _deleting,
          onPopInvokedWithResult: (didPop, _) {
            if (!didPop) _confirmLeave();
          },
          child: Scaffold(
            appBar: AppBar(
              title: Text(dorm.name),
              actions: [
                IconButton(
                  key: const Key('edit_dorm'),
                  tooltip: 'Edit',
                  icon: const Icon(Icons.edit_outlined),
                  onPressed: () => _edit(dorm),
                ),
                IconButton(
                  key: const Key('delete_dorm'),
                  tooltip: 'Delete',
                  icon: const Icon(Icons.delete_outline),
                  onPressed: () => _delete(dorm),
                ),
              ],
            ),
            body: SafeArea(
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(16),
                child: Center(
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: 720),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        // The app bar can cut a long name. This one cannot.
                        Text(
                          dorm.name,
                          style: Theme.of(context).textTheme.headlineSmall,
                        ),
                        const SizedBox(height: 8),
                        _costSection(dorm),
                        _statusSection(dorm),
                        _photoSection(),
                        _notesSection(),
                        _checklistSection(),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),
        );
      },
    );
  }

  Widget _section(String title, List<Widget> children) {
    return Card(
      margin: const EdgeInsets.symmetric(vertical: 8),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(title, style: Theme.of(context).textTheme.titleMedium),
            const SizedBox(height: 12),
            ...children,
          ],
        ),
      ),
    );
  }

  Widget _row(String label, String value, {bool bold = false}) {
    final style = bold ? const TextStyle(fontWeight: FontWeight.bold) : null;
    return MergeSemantics(
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 4),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(child: Text(label, style: style)),
            const SizedBox(width: 16),
            Expanded(
              child: Text(value, style: style, textAlign: TextAlign.end),
            ),
          ],
        ),
      ),
    );
  }

  Widget _costSection(Dorm dorm) {
    return _section('Cost', [
      for (final type in monthlyCostTypes)
        _row(type.label, formatCost(dorm.costs[type])),
      const Divider(),
      _row('Real monthly cost', MonthlyCost.from(dorm.costs).label, bold: true),
      const Divider(),
      _row(CostType.deposit.label, formatCost(dorm.costs[CostType.deposit])),
      _row(
        'Travel time, one way',
        dorm.travelMinutes == null ? 'Unknown' : '${dorm.travelMinutes} min',
      ),
    ]);
  }

  Widget _statusSection(Dorm dorm) {
    return _section('Status', [
      Wrap(
        spacing: 8,
        runSpacing: 8,
        children: [
          for (final status in DormStatus.values)
            ChoiceChip(
              key: Key('status_${status.name}'),
              label: Text(status.label),
              selected: dorm.status == status,
              onSelected: (_) =>
                  _try(() => widget.repository.setStatus(dorm.id, status)),
            ),
        ],
      ),
    ]);
  }

  Widget _photoSection() {
    return StreamBuilder<List<DormPhoto>>(
      stream: _photos,
      builder: (context, snapshot) {
        final photos = snapshot.data ?? const [];
        final canAdd =
            snapshot.hasData && !_addingPhoto && photos.length < maxPhotos;
        return _section('Photos (${photos.length} of $maxPhotos)', [
          const Text('Ask first. Avoid people and IDs.'),
          if (snapshot.hasError) const Text('Could not load the photos.'),
          if (photos.isNotEmpty) ...[
            const SizedBox(height: 12),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                for (final (index, photo) in photos.indexed)
                  Semantics(
                    button: true,
                    label: 'Open photo ${index + 1}',
                    child: InkWell(
                      key: Key('photo_$index'),
                      onTap: () => Navigator.of(context).push(
                        MaterialPageRoute<void>(
                          builder: (_) => PhotoScreen(
                            repository: widget.repository,
                            photo: photo,
                          ),
                        ),
                      ),
                      child: ClipRRect(
                        borderRadius: BorderRadius.circular(8),
                        child: Image.memory(
                          photo.jpeg,
                          key: ValueKey(photo.id),
                          width: 96,
                          height: 96,
                          cacheWidth: 288,
                          fit: BoxFit.cover,
                          excludeFromSemantics: true,
                          gaplessPlayback: true,
                          errorBuilder: (_, _, _) => const SizedBox(
                            width: 96,
                            height: 96,
                            child: Icon(Icons.broken_image_outlined),
                          ),
                        ),
                      ),
                    ),
                  ),
              ],
            ),
          ],
          const SizedBox(height: 12),
          if (_addingPhoto)
            const Row(
              children: [
                SizedBox.square(
                  dimension: 20,
                  child: CircularProgressIndicator(strokeWidth: 2),
                ),
                SizedBox(width: 12),
                Expanded(child: Text('Adding photo...')),
              ],
            )
          else if (photos.length >= maxPhotos)
            const Text(
              'You have the most photos for one dorm. '
              'Delete one to add another.',
            )
          else
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                if (widget.photos.hasCamera)
                  OutlinedButton.icon(
                    key: const Key('take_photo'),
                    onPressed: canAdd ? () => _addPhoto(camera: true) : null,
                    icon: const Icon(Icons.photo_camera_outlined),
                    label: const Text('Take photo'),
                  ),
                OutlinedButton.icon(
                  key: const Key('choose_photo'),
                  onPressed: canAdd ? () => _addPhoto(camera: false) : null,
                  icon: const Icon(Icons.photo_library_outlined),
                  label: const Text('Choose photo'),
                ),
              ],
            ),
        ]);
      },
    );
  }

  Widget _notesSection() {
    return _section('Notes', [
      TextField(
        key: const Key('notes_field'),
        controller: _notes,
        enabled: !_savingNotes,
        minLines: 3,
        maxLines: 10,
        maxLength: maxNotesLength,
        decoration: const InputDecoration(
          hintText: 'Curfew time, advance rent, contact person...',
          border: OutlineInputBorder(),
        ),
      ),
      const SizedBox(height: 8),
      Align(
        alignment: Alignment.centerLeft,
        child: FilledButton(
          key: const Key('save_notes'),
          onPressed: _notesChanged && !_savingNotes ? _saveNotes : null,
          child: const Text('Save notes'),
        ),
      ),
    ]);
  }

  Widget _checklistSection() {
    return StreamBuilder<Map<int, bool>>(
      stream: _answers,
      builder: (context, snapshot) {
        final answers = snapshot.data ?? const {};
        final theme = Theme.of(context);
        return _section('Checklist', [
          Text('${answers.length} of $checklistLength checked'),
          if (snapshot.hasError) const Text('Could not load the checklist.'),
          for (final (title, items) in [
            ('Safety', safetyItems),
            ('House rules', houseRuleItems),
          ]) ...[
            const SizedBox(height: 16),
            Text(title, style: theme.textTheme.titleSmall),
            for (final item in items)
              Padding(
                padding: const EdgeInsets.only(top: 12),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(item.label),
                    const SizedBox(height: 4),
                    Wrap(
                      spacing: 8,
                      runSpacing: 4,
                      children: [
                        for (final (label, value) in [
                          ('Yes', true),
                          ('No', false),
                          ('Not checked', null),
                        ])
                          ChoiceChip(
                            key: Key('item_${item.number}_$value'),
                            label: Text(
                              label,
                              semanticsLabel: '${item.label}: $label',
                            ),
                            selected: answers[item.number] == value,
                            onSelected: snapshot.hasData
                                ? (_) => _try(
                                    () => widget.repository.setAnswer(
                                      widget.dormId,
                                      item.number,
                                      value,
                                    ),
                                  )
                                : null,
                          ),
                      ],
                    ),
                  ],
                ),
              ),
          ],
        ]);
      },
    );
  }
}
