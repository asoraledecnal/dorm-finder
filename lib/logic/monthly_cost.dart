import 'dorm.dart';

const monthlyCostTypes = [
  CostType.rent,
  CostType.water,
  CostType.electricity,
  CostType.wifi,
  CostType.fare,
];

class MonthlyCost {
  const MonthlyCost({
    required this.knownCentavos,
    required this.missing,
    required this.hasEstimate,
  });

  /// The deposit is never included.
  factory MonthlyCost.from(Map<CostType, Cost> costs) {
    var total = 0;
    var hasEstimate = false;
    final missing = <CostType>[];

    for (final type in monthlyCostTypes) {
      final cost = costs[type];
      if (cost == null) {
        missing.add(type);
      } else {
        total += cost.centavos;
        hasEstimate = hasEstimate || cost.isEstimate;
      }
    }

    return MonthlyCost(
      knownCentavos: total,
      missing: missing,
      hasEstimate: hasEstimate,
    );
  }

  final int knownCentavos;
  final List<CostType> missing;
  final bool hasEstimate;

  bool get isComplete => missing.isEmpty;

  String get label {
    final text = isComplete
        ? formatPesos(knownCentavos)
        : 'Incomplete: ${missing.map((type) => type.shortName).join(', ')}';
    return hasEstimate ? '$text · estimate' : text;
  }
}

String formatPesos(int centavos) {
  final pesos = (centavos ~/ 100).toString().replaceAllMapped(
    RegExp(r'\B(?=(\d{3})+$)'),
    (_) => ',',
  );
  final rest = centavos % 100;
  if (rest == 0) return '₱$pesos';
  return '₱$pesos.${rest.toString().padLeft(2, '0')}';
}

String formatCost(Cost? cost) {
  if (cost == null) return 'Unknown';
  if (cost.isIncluded) return 'Included in rent';
  final amount = formatPesos(cost.centavos);
  return cost.isEstimate ? '$amount · estimate' : amount;
}
