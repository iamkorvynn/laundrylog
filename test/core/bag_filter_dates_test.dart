import 'package:flutter_test/flutter_test.dart';
import 'package:laundrylog/core/bag_filter.dart';
import 'package:laundrylog/models/laundry_status.dart';

import '../helpers/test_fakes.dart';

void main() {
  final now = DateTime(2026, 12, 18);

  test('BagStatusFilter.overdue excludes collected bags', () {
    final oldCollected = makeBag(
      expectedReturnDate: DateTime(2026, 12, 1),
      collectedDate: DateTime(2026, 12, 5),
      status: LaundryStatus.collected,
    );
    expect(BagStatusFilter.overdue.matches(oldCollected, now), isFalse);
  });

  test('BagDateFilter.thisMonth matches dropOffDate when not collected', () {
    final bag = makeBag(dropOffDate: DateTime(2026, 12, 2));
    final prev = makeBag(dropOffDate: DateTime(2026, 11, 2));
    expect(BagDateFilter.thisMonth.matches(bag, now), isTrue);
    expect(BagDateFilter.thisMonth.matches(prev, now), isFalse);
  });
}
