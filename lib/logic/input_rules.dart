/// If both fields are null, the input was empty, which means unknown.
typedef ParsedInt = ({int? value, String? error});

const maxNameLength = 100;
const maxTravelMinutes = 600;
const maxNotesLength = 2000;
const maxPhotos = 5;
const maxTravelDays = 31;
const maxCentavos = 99999999;

final _amountPattern = RegExp(r'^(\d{1,3}(,\d{3})+|\d+)(\.\d{1,2})?$');
final _wholeNumberPattern = RegExp(r'^\d+$');
final _leadingZeros = RegExp(r'^0+(?=\d)');

String? validateName(String text) {
  final name = text.trim();
  if (name.isEmpty) return 'Enter a dorm name.';
  if (name.length > maxNameLength) {
    return 'Use $maxNameLength characters or fewer.';
  }
  return null;
}

/// Converts typed pesos to whole centavos without using doubles.
ParsedInt parseAmount(String text) {
  final input = text.trim();
  if (input.isEmpty) return (value: null, error: null);
  if (!_amountPattern.hasMatch(input)) {
    return (value: null, error: 'Enter an amount like 3500 or 3500.50.');
  }

  final parts = input.replaceAll(',', '').split('.');
  final pesos = parts[0].replaceFirst(_leadingZeros, '');
  if (pesos.length > 6) {
    return (value: null, error: 'The highest amount is ₱999,999.99.');
  }
  final centavos = parts.length == 2 ? parts[1].padRight(2, '0') : '00';
  return (value: int.parse(pesos) * 100 + int.parse(centavos), error: null);
}

ParsedInt parseTravelMinutes(String text) {
  final input = text.trim();
  if (input.isEmpty) return (value: null, error: null);

  const message = 'Enter a whole number from 0 to $maxTravelMinutes.';
  if (!_wholeNumberPattern.hasMatch(input)) {
    return (value: null, error: message);
  }
  final digits = input.replaceFirst(_leadingZeros, '');
  if (digits.length > 3 || int.parse(digits) > maxTravelMinutes) {
    return (value: null, error: message);
  }
  return (value: int.parse(digits), error: null);
}

/// Daily round-trip fare times travel days per month, in centavos.
ParsedInt monthlyFare(String dailyFare, String days) {
  final fare = parseAmount(dailyFare);
  if (fare.error != null) return fare;
  final cleanDays = days.trim();
  final dayCount = _wholeNumberPattern.hasMatch(cleanDays)
      ? int.tryParse(cleanDays)
      : null;
  if (fare.value == null || dayCount == null || dayCount > maxTravelDays) {
    return (
      value: null,
      error: 'Enter a daily fare and 0 to $maxTravelDays days.',
    );
  }
  final total = fare.value! * dayCount;
  if (total > maxCentavos) {
    return (value: null, error: 'The highest amount is ₱999,999.99.');
  }
  return (value: total, error: null);
}

/// Text for an amount field, such as 350050 centavos as "3500.50".
String amountText(int centavos) {
  final rest = centavos % 100;
  final pesos = '${centavos ~/ 100}';
  return rest == 0 ? pesos : '$pesos.${rest.toString().padLeft(2, '0')}';
}
