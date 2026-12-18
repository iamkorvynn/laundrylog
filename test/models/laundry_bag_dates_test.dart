import 'package:flutter_test/flutter_test.dart';
import 'package:laundrylog/models/laundry_bag.dart';
import 'package:laundrylog/models/laundry_status.dart';

import '../helpers/test_fakes.dart';

void main() {
  test('LaundryBag overdueDaysAt increments accurately across month boundary', () {
    final bag = makeBag(
      expectedReturnDate: DateTime(2026, 11, 29),
      status: LaundryStatus.washing,
    );
    expect(bag.overdueDaysAt(DateTime(2026, 12, 2)), 3);
  });

  test('LaundryBag daysUntilDueAt is positive for future dates', () {
    final bag = makeBag(expectedReturnDate: DateTime(2026, 12, 25));
    expect(bag.daysUntilDueAt(DateTime(2026, 12, 18)), 7);
  });

  test('LaundryBag fromMap defaults reminderEnabled false when integer is 0', () {
    final bag = LaundryBag.fromMap(const {
      'bag_code': 'B-0',
      'title': 'No Remind',
      'reminder_enabled': 0,
    });
    expect(bag.reminderEnabled, isFalse);
  });
}
