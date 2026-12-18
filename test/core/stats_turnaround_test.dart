import 'package:flutter_test/flutter_test.dart';
import 'package:laundrylog/core/stats_calculator.dart';
import 'package:laundrylog/models/laundry_status.dart';

import '../helpers/test_fakes.dart';

void main() {
  final now = DateTime(2026, 12, 18);

  test('same-day collected bag yields 0.0 average turnaround', () {
    final stats = LaundryStatsCalculator.compute(
      [
        makeBag(
          dropOffDate: DateTime(2026, 12, 10),
          collectedDate: DateTime(2026, 12, 10),
          status: LaundryStatus.collected,
        ),
      ],
      now: now,
    );
    expect(stats.avgTurnaroundDays, 0.0);
  });

  test('active bags never contribute to avgTurnaroundDays', () {
    final stats = LaundryStatsCalculator.compute(
      [
        makeBag(id: 1, status: LaundryStatus.queued),
        makeBag(id: 2, status: LaundryStatus.washing),
        makeBag(id: 3, status: LaundryStatus.ready),
      ],
      now: now,
    );
    expect(stats.avgTurnaroundDays, isNull);
  });
}
