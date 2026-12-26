import 'package:material_ui/material_ui.dart';

import '../logic/input_rules.dart';

/// Returns the monthly fare in centavos. The inputs are not saved.
class FareHelperDialog extends StatefulWidget {
  const FareHelperDialog({super.key});

  @override
  State<FareHelperDialog> createState() => _FareHelperDialogState();
}

class _FareHelperDialogState extends State<FareHelperDialog> {
  final _fare = TextEditingController();
  final _days = TextEditingController();
  String? _error;

  @override
  void dispose() {
    _fare.dispose();
    _days.dispose();
    super.dispose();
  }

  void _use() {
    final result = monthlyFare(_fare.text, _days.text);
    if (result.value == null) {
      setState(() => _error = result.error);
    } else {
      Navigator.of(context).pop(result.value);
    }
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      scrollable: true,
      title: const Text('Monthly fare'),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          TextField(
            key: const Key('daily_fare'),
            controller: _fare,
            autofocus: true,
            keyboardType: const TextInputType.numberWithOptions(decimal: true),
            decoration: const InputDecoration(
              labelText: 'Daily fare, both ways',
              prefixText: '₱ ',
              border: OutlineInputBorder(),
            ),
          ),
          const SizedBox(height: 16),
          TextField(
            key: const Key('travel_days'),
            controller: _days,
            keyboardType: TextInputType.number,
            decoration: const InputDecoration(
              labelText: 'Travel days per month',
              border: OutlineInputBorder(),
            ),
            onSubmitted: (_) => _use(),
          ),
          if (_error != null) ...[
            const SizedBox(height: 12),
            Text(
              _error!,
              style: TextStyle(color: Theme.of(context).colorScheme.error),
            ),
          ],
        ],
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: const Text('Cancel'),
        ),
        FilledButton(
          key: const Key('use_fare'),
          onPressed: _use,
          child: const Text('Use this fare'),
        ),
      ],
    );
  }
}
