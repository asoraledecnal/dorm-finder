import 'package:material_ui/material_ui.dart';

import '../data/dorm_repository.dart';
import '../logic/dorm.dart';
import '../logic/input_rules.dart';
import '../platform/web_storage.dart';
import 'dialogs.dart';
import 'fare_helper_dialog.dart';

enum _CostMode {
  amount('Amount'),
  included('Included in rent'),
  unknown('Unknown');

  const _CostMode(this.label);

  final String label;
}

class _CostInput {
  final controller = TextEditingController();
  _CostMode mode = _CostMode.amount;
  bool isEstimate = false;

  Cost? toCost() {
    switch (mode) {
      case _CostMode.included:
        return const Cost.included();
      case _CostMode.unknown:
        return null;
      case _CostMode.amount:
        final centavos = parseAmount(controller.text).value;
        if (centavos == null) return null;
        return Cost.amount(centavos, isEstimate: isEstimate);
    }
  }
}

class DormFormScreen extends StatefulWidget {
  const DormFormScreen({super.key, required this.repository, this.dorm});

  final DormRepository repository;

  /// The dorm to edit, or null to add one.
  final Dorm? dorm;

  @override
  State<DormFormScreen> createState() => _DormFormScreenState();
}

class _DormFormScreenState extends State<DormFormScreen> {
  final _formKey = GlobalKey<FormState>();
  final _name = TextEditingController();
  final _travel = TextEditingController();
  final _costs = {for (final type in CostType.values) type: _CostInput()};

  bool _hasChanges = false;
  bool _saving = false;
  String? _message;

  @override
  void initState() {
    super.initState();
    final dorm = widget.dorm;
    if (dorm == null) return;
    _name.text = dorm.name;
    _travel.text = dorm.travelMinutes?.toString() ?? '';
    for (final MapEntry(key: type, value: input) in _costs.entries) {
      final cost = dorm.costs[type];
      if (cost == null) {
        input.mode = _CostMode.unknown;
      } else if (cost.isIncluded) {
        input.mode = _CostMode.included;
      } else {
        input.controller.text = amountText(cost.centavos);
        input.isEstimate = cost.isEstimate;
      }
    }
  }

  @override
  void dispose() {
    _name.dispose();
    _travel.dispose();
    for (final input in _costs.values) {
      input.controller.dispose();
    }
    super.dispose();
  }

  void _markChanged() {
    if (!_hasChanges) setState(() => _hasChanges = true);
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) {
      setState(() => _message = 'Not saved. Fix the fields with errors.');
      return;
    }

    final costs = <CostType, Cost>{};
    for (final entry in _costs.entries) {
      final cost = entry.value.toCost();
      if (cost != null) costs[entry.key] = cost;
    }
    final draft = DormDraft(
      name: _name.text.trim(),
      travelMinutes: parseTravelMinutes(_travel.text).value,
      costs: costs,
    );

    setState(() {
      _saving = true;
      _message = null;
    });
    try {
      final dorm = widget.dorm;
      final int id;
      if (dorm == null) {
        id = await widget.repository.addDorm(draft);
        askToKeepData();
      } else {
        id = dorm.id;
        await widget.repository.updateDorm(id, draft);
      }
      if (!mounted) return;
      Navigator.of(context).pop(id);
    } catch (_) {
      // Do not log the error. It could contain the user's data.
      if (!mounted) return;
      setState(() {
        _saving = false;
        _message = 'Could not save. Your text is still here. Try again.';
      });
    }
  }

  Future<void> _confirmLeave() async {
    if (await confirmLeave(context) && mounted) Navigator.of(context).pop();
  }

  Future<void> _openFareHelper() async {
    final centavos = await showDialog<int>(
      context: context,
      builder: (_) => const FareHelperDialog(),
    );
    if (centavos == null || !mounted) return;
    setState(() {
      _costs[CostType.fare]!
        ..mode = _CostMode.amount
        ..controller.text = amountText(centavos);
      _hasChanges = true;
    });
  }

  Widget _buildCost(CostType type) {
    final input = _costs[type]!;
    return Padding(
      padding: const EdgeInsets.only(top: 24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(type.label, style: Theme.of(context).textTheme.titleMedium),
          const SizedBox(height: 8),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              for (final mode in _CostMode.values)
                if (mode != _CostMode.included || type.canBeIncluded)
                  ChoiceChip(
                    key: Key('${type.name}_${mode.name}'),
                    label: Text(mode.label),
                    selected: input.mode == mode,
                    onSelected: _saving
                        ? null
                        : (_) => setState(() {
                            input.mode = mode;
                            _hasChanges = true;
                          }),
                  ),
            ],
          ),
          if (input.mode == _CostMode.amount) ...[
            const SizedBox(height: 8),
            TextFormField(
              key: Key('${type.name}_field'),
              controller: input.controller,
              enabled: !_saving,
              keyboardType: const TextInputType.numberWithOptions(
                decimal: true,
              ),
              decoration: InputDecoration(
                labelText: '${type.label} amount',
                prefixText: '₱ ',
                helperText: 'Leave empty if unknown.',
                helperMaxLines: 2,
                errorMaxLines: 3,
                border: const OutlineInputBorder(),
              ),
              validator: (text) => parseAmount(text ?? '').error,
            ),
            CheckboxListTile(
              key: Key('${type.name}_estimate'),
              contentPadding: EdgeInsets.zero,
              controlAffinity: ListTileControlAffinity.leading,
              title: const Text('Estimate'),
              value: input.isEstimate,
              onChanged: _saving
                  ? null
                  : (value) => setState(() {
                      input.isEstimate = value ?? false;
                      _hasChanges = true;
                    }),
            ),
          ],
          if (type == CostType.fare)
            TextButton.icon(
              key: const Key('fare_helper'),
              onPressed: _saving ? null : _openFareHelper,
              icon: const Icon(Icons.calculate_outlined),
              label: const Text('Work it out from the daily fare'),
            ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return PopScope<Object?>(
      canPop: !_hasChanges && !_saving,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop && !_saving) _confirmLeave();
      },
      child: Scaffold(
        appBar: AppBar(
          title: Text(widget.dorm == null ? 'Add dorm' : 'Edit dorm'),
        ),
        body: SingleChildScrollView(
          padding: const EdgeInsets.all(16),
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 600),
              child: Form(
                key: _formKey,
                onChanged: _markChanged,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    TextFormField(
                      key: const Key('name_field'),
                      controller: _name,
                      enabled: !_saving,
                      decoration: const InputDecoration(
                        labelText: 'Dorm name (required)',
                        errorMaxLines: 3,
                        border: OutlineInputBorder(),
                      ),
                      validator: (text) => validateName(text ?? ''),
                    ),
                    for (final type in CostType.values) _buildCost(type),
                    const SizedBox(height: 24),
                    TextFormField(
                      key: const Key('travel_field'),
                      controller: _travel,
                      enabled: !_saving,
                      keyboardType: TextInputType.number,
                      decoration: const InputDecoration(
                        labelText: 'One-way travel time (minutes)',
                        helperText: 'Leave empty if unknown.',
                        helperMaxLines: 2,
                        errorMaxLines: 3,
                        border: OutlineInputBorder(),
                      ),
                      validator: (text) => parseTravelMinutes(text ?? '').error,
                    ),
                    const SizedBox(height: 24),
                    if (_message != null)
                      Padding(
                        padding: const EdgeInsets.only(bottom: 12),
                        child: Text(
                          _message!,
                          style: TextStyle(
                            color: Theme.of(context).colorScheme.error,
                          ),
                        ),
                      ),
                    FilledButton(
                      key: const Key('save_button'),
                      onPressed: _saving ? null : _save,
                      child: Text(_saving ? 'Saving...' : 'Save'),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
