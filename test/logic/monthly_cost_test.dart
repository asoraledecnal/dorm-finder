import 'package:dorm_finder/logic/dorm.dart';
import 'package:dorm_finder/logic/monthly_cost.dart';
import 'package:flutter_test/flutter_test.dart';

const dormA = {
  CostType.rent: Cost.amount(350000),
  CostType.water: Cost.amount(30000),
  CostType.electricity: Cost.amount(50000),
  CostType.wifi: Cost.amount(40000),
  CostType.fare: Cost.amount(130000),
};

const dormB = {
  CostType.rent: Cost.amount(450000),
  CostType.water: Cost.included(),
  CostType.electricity: Cost.included(),
  CostType.wifi: Cost.included(),
  CostType.fare: Cost.amount(30000),
};

void main() {
  final cases = <(String, Map<CostType, Cost>, String)>[
    ('Dorm A from the brief', dormA, '₱6,000'),
    ('Dorm B with included bills', dormB, '₱4,800'),
    ('missing water', {...dormA}..remove(CostType.water), 'Incomplete: water'),
    (
      'two missing costs',
      {...dormA}
        ..remove(CostType.wifi)
        ..remove(CostType.fare),
      'Incomplete: Wi-Fi, monthly fare',
    ),
    (
      'all costs missing',
      {},
      'Incomplete: rent, water, electricity, Wi-Fi, monthly fare',
    ),
    (
      'all zero',
      {for (final type in monthlyCostTypes) type: const Cost.amount(0)},
      '₱0',
    ),
    (
      'exact centavos',
      {
        for (final type in monthlyCostTypes) type: const Cost.amount(1),
        CostType.rent: const Cost.amount(10),
        CostType.water: const Cost.amount(20),
      },
      '₱0.33',
    ),
    (
      'highest amounts',
      {for (final type in monthlyCostTypes) type: const Cost.amount(99999999)},
      '₱4,999,999.95',
    ),
    (
      'deposit is not added',
      {...dormA, CostType.deposit: const Cost.amount(350000)},
      '₱6,000',
    ),
    (
      'estimated electricity',
      {
        ...dormA,
        CostType.electricity: const Cost.amount(50000, isEstimate: true),
      },
      '₱6,000 · estimate',
    ),
    (
      'estimated deposit does not mark the total',
      {...dormA, CostType.deposit: const Cost.amount(350000, isEstimate: true)},
      '₱6,000',
    ),
  ];

  group('FR-12, FR-13 and NFR-3', () {
    for (final (name, costs, expected) in cases) {
      test(name, () => expect(MonthlyCost.from(costs).label, expected));
    }
  });

  test('FR-2 and FR-5 format single costs', () {
    expect(formatCost(null), 'Unknown');
    expect(formatCost(const Cost.included()), 'Included in rent');
    expect(formatCost(const Cost.amount(0)), '₱0');
    expect(
      formatCost(const Cost.amount(50000, isEstimate: true)),
      '₱500 · estimate',
    );
  });
}
