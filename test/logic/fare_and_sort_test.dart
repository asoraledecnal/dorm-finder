import 'package:dorm_finder/logic/checklist.dart';
import 'package:dorm_finder/logic/dorm.dart';
import 'package:dorm_finder/logic/input_rules.dart';
import 'package:dorm_finder/logic/sort_dorms.dart';
import 'package:flutter_test/flutter_test.dart';

Dorm dorm(
  int id,
  String name,
  List<int?> monthly, {
  int? travel,
  DormStatus status = DormStatus.newDorm,
}) => Dorm(
  id: id,
  name: name,
  travelMinutes: travel,
  status: status,
  costs: {
    for (final (index, centavos) in monthly.indexed)
      if (centavos != null) CostType.values[index]: Cost.amount(centavos),
  },
);

void main() {
  test('FR-6 fare helper (F-13, F-14)', () {
    expect(monthlyFare('60', '22').value, 132000);
    expect(monthlyFare('60', '0').value, 0);
    expect(monthlyFare('60', '31').value, 186000);
    expect(monthlyFare('12.50', '22').value, 27500);
    for (final (fare, days) in [
      ('60', '32'),
      ('60', '-1'),
      ('60', '1.5'),
      ('60', ''),
      ('', '22'),
      ('abc', '22'),
      ('50000', '31'),
      ('60', '99999999999999999999'),
    ]) {
      final result = monthlyFare(fare, days);
      expect(result.value, isNull, reason: '$fare x $days');
      expect(result.error, isNotNull, reason: '$fare x $days');
    }
  });

  test('amount text goes back to the same amount', () {
    for (final centavos in [0, 1, 50, 100, 350050, maxCentavos]) {
      expect(parseAmount(amountText(centavos)).value, centavos);
    }
  });

  group('FR-15 sorting with the test plan dorms (F-23)', () {
    final dorms = [
      dorm(1, 'A', [350000, 30000, 50000, 40000, 130000], travel: 25),
      dorm(2, 'B', [450000, 0, 0, 0, 30000], travel: 15),
      dorm(3, 'C', [400000, null, 60000, 0, 50000], travel: 10),
      dorm(4, 'D', [500000, 20000, 70000, 30050, 0]),
      dorm(5, 'E', [300025, 15025, 45050, 0, 90000], travel: 40),
    ];
    String names(DormSort sort) =>
        sortDorms(dorms, sort).map((dorm) => dorm.name).join();

    test('cost, incomplete last', () => expect(names(DormSort.cost), 'EBADC'));
    test('travel, unknown last', () => expect(names(DormSort.travel), 'CBAED'));
  });

  test('FR-15 ties sort by name (F-24)', () {
    final sorted = sortDorms([
      dorm(1, 'dorm B', [1, 1, 1, 1, 1], travel: 5),
      dorm(2, 'Alpha', [1, 1, 1, 1, 1], travel: 5),
    ], DormSort.cost);
    expect(sorted.first.name, 'Alpha');
  });

  test('FR-16 hides only rejected dorms', () {
    final dorms = [
      dorm(1, 'A', [], status: DormStatus.rejected),
      dorm(2, 'B', [], status: DormStatus.visited),
    ];
    expect(sortDorms(dorms, DormSort.cost), hasLength(2));
    final shown = sortDorms(dorms, DormSort.cost, hideRejected: true);
    expect(shown.single.name, 'B');
  });

  test('FR-10 has the 10 agreed items, numbered 1 to 10', () {
    final numbers = [
      for (final item in [...safetyItems, ...houseRuleItems]) item.number,
    ];
    expect(numbers, [for (var i = 1; i <= checklistLength; i++) i]);
  });
}
