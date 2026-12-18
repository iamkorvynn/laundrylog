import 'package:flutter_test/flutter_test.dart';
import 'package:laundrylog/core/stats_calculator.dart';
import 'package:laundrylog/models/laundry_status.dart';

import '../helpers/test_fakes.dart';

void main() {
  final now = DateTime(2026, 12, 18);

  group('LaundryStatsCalculator', () {
    test('returns empty zeroed stats for empty list', () {
      final stats = LaundryStatsCalculator.compute([], now: now);
      expect(stats.isEmpty, isTrue);
      expect(stats.totalBags, 0);
      expect(stats.activeBags, 0);
      expect(stats.overdueCount, 0);
      expect(stats.totalSpend, 0);
      expect(stats.avgTurnaroundDays, isNull);
      expect(stats.avgCostPerBag, 0);
      expect(stats.avgCostPerItem, 0);
      expect(stats.totalItems, 0);
      expect(stats.maxMonthlySpend, 0);
      expect(stats.monthlySpendSeries.length, 6);
      expect(stats.topItemTypes, isEmpty);
      expect(stats.topColors, isEmpty);
    });

    test('computes status counts, overdue, deltas, and spend series', () {
      final bags = [
        makeBag(
          id: 1,
          dropOffDate: DateTime(2026, 12, 2),
          expectedReturnDate: DateTime(2026, 12, 4),
          status: LaundryStatus.queued, // overdue
          cost: 100,
          items: [
            makeItem(itemType: 'Shirt', count: 3, color: 'White'),
            makeItem(itemType: 'Towel', count: 1, color: 'Blue'),
          ],
        ),
        makeBag(
          id: 2,
          dropOffDate: DateTime(2026, 12, 10),
          expectedReturnDate: DateTime(2026, 12, 20),
          status: LaundryStatus.washing,
          cost: 200,
          items: [makeItem(itemType: 'Jeans', count: 2, color: 'Blue')],
        ),
        makeBag(
          id: 3,
          dropOffDate: DateTime(2026, 12, 12),
          expectedReturnDate: DateTime(2026, 12, 19),
          status: LaundryStatus.ready,
          cost: 150,
          items: [makeItem(itemType: 'Shirt', count: 2, color: 'Black')],
        ),
        makeBag(
          id: 4,
          dropOffDate: DateTime(2026, 11, 5),
          expectedReturnDate: DateTime(2026, 11, 7),
          collectedDate: DateTime(2026, 11, 7), // 2d
          status: LaundryStatus.collected,
          cost: 120,
          items: [makeItem(itemType: 'Shirt', count: 4, color: 'White')],
        ),
        makeBag(
          id: 5,
          dropOffDate: DateTime(2026, 10, 1),
          expectedReturnDate: DateTime(2026, 10, 5),
          collectedDate: DateTime(2026, 10, 5), // 4d
          status: LaundryStatus.collected,
          cost: 80,
          items: [makeItem(itemType: 'Bedsheet', count: 1, color: 'Beige')],
        ),
      ];

      final stats = LaundryStatsCalculator.compute(bags, now: now);
      expect(stats.isEmpty, isFalse);
      expect(stats.totalBags, 5);
      expect(stats.activeBags, 3);
      expect(stats.countForStatus(LaundryStatus.queued), 1);
      expect(stats.countForStatus(LaundryStatus.washing), 1);
      expect(stats.countForStatus(LaundryStatus.ready), 1);
      expect(stats.countForStatus(LaundryStatus.collected), 2);
      expect(stats.overdueCount, 1);

      expect(stats.bagsThisMonth, 3);
      expect(stats.bagsLastMonth, 1);
      expect(stats.bagsMonthDelta, 2);

      expect(stats.spendThisMonth, 450);
      expect(stats.spendLastMonth, 120);
      expect(stats.spendMonthDelta, 330);
      expect(stats.totalSpend, 650);

      expect(stats.avgTurnaroundDays, 3.0);
      expect(stats.totalItems, 13);
      expect(stats.avgCostPerBag, 130.0);
      expect(stats.avgCostPerItem, closeTo(50.0, 0.001));
      expect(stats.maxMonthlySpend, 450);

      expect(stats.monthlySpendSeries.length, 6);
      expect(stats.monthlySpendSeries.last.month, DateTime(2026, 12));
      expect(stats.monthlySpendSeries.last.totalSpend, 450);
      expect(stats.monthlySpendSeries.last.bagCount, 3);
      expect(stats.monthlySpendSeries[4].totalSpend, 120);
      expect(stats.monthlySpendSeries[3].totalSpend, 80);

      expect(stats.topItemTypes.first.label, 'Shirt');
      expect(stats.topItemTypes.first.count, 9);
      expect(stats.topColors.first.label, 'White');
      expect(stats.topColors.first.count, 7);
    });

    test('clamps months and respects topLimit', () {
      final bags = [
        makeBag(
          id: 1,
          dropOffDate: DateTime(2026, 12, 1),
          items: [
            for (var i = 0; i < 8; i++)
              makeItem(itemType: 'Type$i', count: i + 1, color: 'Color$i'),
          ],
        ),
      ];
      final stats = LaundryStatsCalculator.compute(
        bags,
        now: now,
        months: 3,
        topLimit: 4,
      );
      expect(stats.monthlySpendSeries.length, 3);
      expect(stats.topItemTypes.length, 4);
      expect(stats.topColors.length, 4);
      expect(stats.topItemTypes.first.label, 'Type7');
    });

    test('handles year-boundary month series cleanly (January)', () {
      final janNow = DateTime(2027, 1, 15);
      final stats = LaundryStatsCalculator.compute(
        [
          makeBag(
            id: 1,
            dropOffDate: DateTime(2026, 12, 20),
            cost: 90,
          ),
          makeBag(
            id: 2,
            dropOffDate: DateTime(2027, 1, 5),
            cost: 110,
          ),
        ],
        now: janNow,
        months: 4,
      );
      expect(stats.monthlySpendSeries.map((p) => p.month), [
        DateTime(2026, 10),
        DateTime(2026, 11),
        DateTime(2026, 12),
        DateTime(2027, 1),
      ]);
      expect(stats.bagsLastMonth, 1);
      expect(stats.spendLastMonth, 90);
      expect(stats.bagsThisMonth, 1);
      expect(stats.spendThisMonth, 110);
    });
  });
}
