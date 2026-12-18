import 'package:flutter_test/flutter_test.dart';
import 'package:laundrylog/core/formatters.dart';
import 'package:laundrylog/models/laundry_status.dart';

import '../helpers/test_fakes.dart';

void main() {
  group('LaundryFormatters dates and times', () {
    final dt = DateTime(2026, 12, 18, 9, 5);

    test('formats shortDate, fullDate, monthYear, shortMonth', () {
      expect(LaundryFormatters.shortDate(dt), '18 Dec');
      expect(LaundryFormatters.fullDate(dt), '18 Dec 2026');
      expect(LaundryFormatters.monthYear(dt), 'December 2026');
      expect(LaundryFormatters.shortMonth(dt), 'Dec');
    });

    test('formats dateTime, time, and timeOfDay', () {
      expect(LaundryFormatters.dateTime(dt), contains('18 Dec'));
      expect(LaundryFormatters.dateTime(dt), contains('9:05'));
      expect(LaundryFormatters.time(dt), contains('9:05'));
      expect(LaundryFormatters.timeOfDay(18, 30), contains('6:30'));
    });

    test('timeOfDay clamps invalid hour and minute values', () {
      expect(LaundryFormatters.timeOfDay(-5, 99), isNotEmpty);
      expect(LaundryFormatters.timeOfDay(40, -1), isNotEmpty);
    });
  });

  group('LaundryFormatters.currency', () {
    test('omits decimals for whole numbers by default', () {
      expect(LaundryFormatters.currency(120, '₹'), '₹120');
      expect(LaundryFormatters.currency(0, '\$'), '\$0');
      expect(LaundryFormatters.currency(1250, '₹'), '₹1,250');
    });

    test('includes two decimals when fractional or forced', () {
      expect(LaundryFormatters.currency(99.5, '₹'), '₹99.50');
      expect(LaundryFormatters.currency(100, '€', forceDecimals: true), '€100.00');
    });

    test('handles negative and non-finite values safely', () {
      expect(LaundryFormatters.currency(-45, '\$'), '-\$45');
      expect(LaundryFormatters.currency(double.nan, '₹'), '₹0');
      expect(LaundryFormatters.currency(double.infinity, '₹'), '₹0');
    });
  });

  group('LaundryFormatters.relativeDueLabel', () {
    test('handles collected bags with and without collectedDate', () {
      final withDate = makeBag(
        status: LaundryStatus.collected,
        collectedDate: DateTime(2026, 12, 16),
      );
      expect(
        LaundryFormatters.relativeDueLabel(withDate, kTestNow),
        'Collected 16 Dec',
      );
      final withoutDate = makeBag(status: LaundryStatus.collected);
      expect(
        LaundryFormatters.relativeDueLabel(withoutDate, kTestNow),
        'Collected',
      );
    });

    test('handles overdue singular and plural', () {
      final oneDay = makeBag(expectedReturnDate: DateTime(2026, 12, 17));
      final threeDays = makeBag(expectedReturnDate: DateTime(2026, 12, 15));
      expect(
        LaundryFormatters.relativeDueLabel(oneDay, kTestNow),
        '1 day overdue',
      );
      expect(
        LaundryFormatters.relativeDueLabel(threeDays, kTestNow),
        '3 days overdue',
      );
    });

    test('handles today, tomorrow, and future dates', () {
      expect(
        LaundryFormatters.relativeDueLabel(
          makeBag(expectedReturnDate: DateTime(2026, 12, 18)),
          kTestNow,
        ),
        'Due today',
      );
      expect(
        LaundryFormatters.relativeDueLabel(
          makeBag(expectedReturnDate: DateTime(2026, 12, 19)),
          kTestNow,
        ),
        'Due tomorrow',
      );
      expect(
        LaundryFormatters.relativeDueLabel(
          makeBag(expectedReturnDate: DateTime(2026, 12, 22)),
          kTestNow,
        ),
        'Due in 4 days',
      );
    });
  });

  group('LaundryFormatters counts, turnaround, and bag codes', () {
    test('pluralizes itemCount and bagCount', () {
      expect(LaundryFormatters.itemCount(0), '0 items');
      expect(LaundryFormatters.itemCount(1), '1 item');
      expect(LaundryFormatters.itemCount(5), '5 items');
      expect(LaundryFormatters.bagCount(0), '0 bags');
      expect(LaundryFormatters.bagCount(1), '1 bag');
      expect(LaundryFormatters.bagCount(3), '3 bags');
    });

    test('formats turnaround durations', () {
      expect(LaundryFormatters.turnaround(null), '—');
      expect(LaundryFormatters.turnaround(0), 'Same day');
      expect(LaundryFormatters.turnaround(2.0), '2d');
      expect(LaundryFormatters.turnaround(2.5), '2.5d');
    });

    test('suggestBagCode pads and skips used codes case-insensitively', () {
      expect(LaundryFormatters.suggestBagCode(0), 'BAG-001');
      expect(
        LaundryFormatters.suggestBagCode(
          2,
          usedCodes: ['bag-003', 'BAG-004'],
        ),
        'BAG-005',
      );
    });
  });
}
