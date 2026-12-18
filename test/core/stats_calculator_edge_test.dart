import 'package:flutter_test/flutter_test.dart';
import 'package:laundrylog/core/stats_calculator.dart';
import 'package:laundrylog/models/laundry_status.dart';

import '../helpers/test_fakes.dart';

void main() {
  final now = DateTime(2026, 12, 18);

  group('LaundryStatsCalculator edge cases', () {
    test('ignores bags with blank item types or colors in rankings', () {
      final stats = LaundryStatsCalculator.compute(
        [
          makeBag(
            id: 1,
            items: [
              makeItem(itemType: '   ', count: 5, color: '  '),
              makeItem(itemType: 'Shirt', count: 2, color: 'White'),
            ],
          ),
        ],
        now: now,
      );
      expect(stats.topItemTypes.single.label, 'Shirt');
      expect(stats.topColors.single.label, 'White');
      expect(stats.totalItems, 7);
    });

    test('ranks tied garment categories alphabetically', () {
      final stats = LaundryStatsCalculator.compute(
        [
          makeBag(
            id: 1,
            items: [
              makeItem(itemType: 'Towel', count: 3, color: 'Red'),
              makeItem(itemType: 'Jeans', count: 3, color: 'Blue'),
              makeItem(itemType: 'Shirt', count: 3, color: 'Black'),
            ],
          ),
        ],
        now: now,
      );
      expect(stats.topItemTypes.map((e) => e.label), ['Jeans', 'Shirt', 'Towel']);
      expect(stats.topColors.map((e) => e.label), ['Black', 'Blue', 'Red']);
    });

    test('clamps months below 1 to 1 and above 24 to 24', () {
      final minStats = LaundryStatsCalculator.compute([], now: now, months: 0);
      final maxStats = LaundryStatsCalculator.compute([], now: now, months: 99);
      expect(minStats.monthlySpendSeries.length, 1);
      expect(maxStats.monthlySpendSeries.length, 24);
    });

    test('handles bags with zero cost and zero items without division error', () {
      final stats = LaundryStatsCalculator.compute(
        [makeBag(id: 1, cost: 0, items: const [])],
        now: now,
      );
      expect(stats.avgCostPerBag, 0.0);
      expect(stats.avgCostPerItem, 0.0);
      expect(stats.totalSpend, 0.0);
      expect(stats.totalItems, 0);
    });

    test('excludes bags older than series window from monthlySpendSeries totals', () {
      final stats = LaundryStatsCalculator.compute(
        [
          makeBag(
            id: 1,
            dropOffDate: DateTime(2025, 1, 10),
            cost: 500,
          ),
        ],
        now: now,
        months: 6,
      );
      expect(stats.totalSpend, 500);
      expect(stats.maxMonthlySpend, 0);
    });

    test('computes negative month deltas when spend drops', () {
      final stats = LaundryStatsCalculator.compute(
        [
          makeBag(id: 1, dropOffDate: DateTime(2026, 11, 5), cost: 300),
          makeBag(id: 2, dropOffDate: DateTime(2026, 11, 15), cost: 200),
          makeBag(id: 3, dropOffDate: DateTime(2026, 12, 10), cost: 150),
        ],
        now: now,
      );
      expect(stats.bagsMonthDelta, -1);
      expect(stats.spendMonthDelta, -350);
    });

    test('countForStatus matches individual fields for every status', () {
      final stats = LaundryStatsCalculator.compute(
        [
          makeBag(id: 1, status: LaundryStatus.queued),
          makeBag(id: 2, status: LaundryStatus.queued),
          makeBag(id: 3, status: LaundryStatus.washing),
          makeBag(id: 4, status: LaundryStatus.ready),
          makeBag(id: 5, status: LaundryStatus.collected),
        ],
        now: now,
      );
      expect(stats.countForStatus(LaundryStatus.queued), stats.queuedCount);
      expect(stats.countForStatus(LaundryStatus.washing), stats.washingCount);
      expect(stats.countForStatus(LaundryStatus.ready), stats.readyCount);
      expect(stats.countForStatus(LaundryStatus.collected), stats.collectedCount);
      expect(stats.activeBags, 4);
    });
  });
}
