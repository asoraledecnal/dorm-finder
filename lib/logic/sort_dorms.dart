import 'dorm.dart';
import 'monthly_cost.dart';

enum DormSort {
  cost('Monthly cost'),
  travel('Travel time');

  const DormSort(this.label);

  final String label;
}

/// Lowest first. Unknown values go last. Ties are sorted by name.
List<Dorm> sortDorms(
  Iterable<Dorm> dorms,
  DormSort sort, {
  bool hideRejected = false,
}) {
  int? valueOf(Dorm dorm) {
    if (sort == DormSort.travel) return dorm.travelMinutes;
    final cost = MonthlyCost.from(dorm.costs);
    return cost.isComplete ? cost.knownCentavos : null;
  }

  final rows = [
    for (final dorm in dorms)
      if (!hideRejected || dorm.status != DormStatus.rejected)
        (dorm: dorm, value: valueOf(dorm)),
  ];
  rows.sort((a, b) {
    final first = a.value;
    final second = b.value;
    if (first != second) {
      if (first == null) return 1;
      if (second == null) return -1;
      return first.compareTo(second);
    }
    final byName = a.dorm.name.toLowerCase().compareTo(
      b.dorm.name.toLowerCase(),
    );
    return byName != 0 ? byName : a.dorm.id.compareTo(b.dorm.id);
  });
  return [for (final row in rows) row.dorm];
}
