enum CostType {
  rent('Rent', 'rent'),
  water('Water', 'water'),
  electricity('Electricity', 'electricity'),
  wifi('Wi-Fi', 'Wi-Fi'),
  fare('Monthly fare', 'monthly fare'),
  deposit('Deposit (one-time)', 'deposit');

  const CostType(this.label, this.shortName);

  final String label;
  final String shortName;

  bool get canBeIncluded =>
      this == CostType.water ||
      this == CostType.electricity ||
      this == CostType.wifi;
}

enum DormStatus {
  newDorm('New'),
  contacted('Contacted'),
  visited('Visited'),
  rejected('Rejected');

  const DormStatus(this.label);

  final String label;
}

/// A known cost. An unknown cost has no entry in the costs map.
class Cost {
  const Cost.amount(this.centavos, {this.isEstimate = false})
    : isIncluded = false;

  const Cost.included() : centavos = 0, isIncluded = true, isEstimate = false;

  final int centavos;
  final bool isIncluded;
  final bool isEstimate;
}

/// Form data that has not been saved yet.
class DormDraft {
  const DormDraft({
    required this.name,
    this.travelMinutes,
    this.costs = const {},
    this.notes = '',
    this.listingId,
  });

  final String name;
  final int? travelMinutes;
  final Map<CostType, Cost> costs;

  /// Used only for a new dorm. An edit does not change these two.
  final String notes;
  final String? listingId;
}

class Dorm {
  const Dorm({
    required this.id,
    required this.name,
    required this.travelMinutes,
    required this.status,
    required this.costs,
    this.notes = '',
    this.listingId,
  });

  final int id;
  final String name;
  final int? travelMinutes;
  final DormStatus status;
  final Map<CostType, Cost> costs;
  final String notes;

  /// The search list entry this came from. Null if typed in by hand.
  final String? listingId;
}
