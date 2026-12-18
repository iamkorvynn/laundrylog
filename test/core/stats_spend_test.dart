import 'package:flutter_test/flutter_test.dart';
import 'package:laundrylog/core/stats_calculator.dart';
import 'package:laundrylog/models/laundry_status.dart';

import '../helpers/test_fakes.dart';

void main() {
  test('overdueCount ignores collected bags even with past expected dates', () {
    final now = DateTime(2026, 12, 18);
    final stats = LaundryStatsCalculator.compute(
      [
        makeBag(
          id: 1,
          expectedReturnDate: DateTime(2026, 12, 10),
          status: LaundryStatus.collected,
          collectedDate: DateTime(2026, 12, 12),
        ),
        makeBag(
          id: 2,
          expectedReturnDate: DateTime(2026, 12, 10),
          status: LaundryStatus.queued,
        ),
      ],
      now: now,
    );
    expect(stats.overdueCount, 1);
  });

  test('maxMonthlySpend picks the highest spend month in series', () {
    final now = DateTime(2026, 12, 18);
    final stats = LaundryStatsCalculator.compute(
      [
        makeBag(id: 1, dropOffDate: DateTime(2026, 9, 5), cost: 500),
        makeBag(id: 2, dropOffDate: DateTime(2026, 12, 5), cost: 200),
      ],
      now: now,
    );
    expect(stats.maxMonthlySpend, 500);
  });
}
