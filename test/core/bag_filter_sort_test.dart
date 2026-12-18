import 'package:flutter_test/flutter_test.dart';
import 'package:laundrylog/core/bag_filter.dart';

import '../helpers/test_fakes.dart';

void main() {
  final now = DateTime(2026, 12, 18);

  test('dueSoonest places overdue bags ahead of upcoming bags', () {
    final upcoming = makeBag(id: 1, expectedReturnDate: DateTime(2026, 12, 19));
    final overdue = makeBag(id: 2, expectedReturnDate: DateTime(2026, 12, 15));
    final sorted = BagQueryEngine.apply(
      bags: [upcoming, overdue],
      now: now,
      sort: BagSortOption.dueSoonest,
    );
    expect(sorted.map((b) => b.id), [2, 1]);
  });

  test('mostItems orders highest totalItemCount first', () {
    final small = makeBag(id: 1, items: [makeItem(count: 2)]);
    final large = makeBag(id: 2, items: [makeItem(count: 9)]);
    final sorted = BagQueryEngine.apply(
      bags: [small, large],
      now: now,
      sort: BagSortOption.mostItems,
    );
    expect(sorted.map((b) => b.id), [2, 1]);
  });

  test('oldestDropOff orders earliest date first', () {
    final newer = makeBag(id: 1, dropOffDate: DateTime(2026, 12, 15));
    final older = makeBag(id: 2, dropOffDate: DateTime(2026, 12, 1));
    final sorted = BagQueryEngine.apply(
      bags: [newer, older],
      now: now,
      sort: BagSortOption.oldestDropOff,
    );
    expect(sorted.map((b) => b.id), [2, 1]);
  });
}
