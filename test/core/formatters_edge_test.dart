import 'package:flutter_test/flutter_test.dart';
import 'package:laundrylog/core/formatters.dart';
import 'package:laundrylog/models/laundry_status.dart';

import '../helpers/test_fakes.dart';

void main() {
  group('LaundryFormatters edge cases', () {
    test('currency formats negative, non-finite, and forced decimals', () {
      expect(LaundryFormatters.currency(-120, '₹'), '-₹120');
      expect(LaundryFormatters.currency(double.nan, '\$'), '\$0');
      expect(LaundryFormatters.currency(double.infinity, '€'), '€0');
      expect(
        LaundryFormatters.currency(120, '₹', forceDecimals: true),
        '₹120.00',
      );
      expect(LaundryFormatters.currency(1250.5, '\$'), '\$1,250.50');
    });

    test('timeOfDay clamps out-of-range hour and minute', () {
      expect(LaundryFormatters.timeOfDay(-5, -10), '12:00 AM');
      expect(LaundryFormatters.timeOfDay(29, 99), '11:59 PM');
      expect(LaundryFormatters.timeOfDay(9, 5), '9:05 AM');
    });

    test('relativeDueLabel handles collected bag with null collectedDate', () {
      final bag = makeBag(status: LaundryStatus.collected, collectedDate: null);
      expect(LaundryFormatters.relativeDueLabel(bag, DateTime(2026, 12, 18)), 'Collected');
    });

    test('relativeDueLabel covers singular overdue, today, tomorrow, future', () {
      final now = DateTime(2026, 12, 18);
      expect(
        LaundryFormatters.relativeDueLabel(
          makeBag(expectedReturnDate: DateTime(2026, 12, 17)),
          now,
        ),
        '1 day overdue',
      );
      expect(
        LaundryFormatters.relativeDueLabel(
          makeBag(expectedReturnDate: DateTime(2026, 12, 15)),
          now,
        ),
        '3 days overdue',
      );
      expect(
        LaundryFormatters.relativeDueLabel(
          makeBag(expectedReturnDate: DateTime(2026, 12, 18)),
          now,
        ),
        'Due today',
      );
      expect(
        LaundryFormatters.relativeDueLabel(
          makeBag(expectedReturnDate: DateTime(2026, 12, 19)),
          now,
        ),
        'Due tomorrow',
      );
      expect(
        LaundryFormatters.relativeDueLabel(
          makeBag(expectedReturnDate: DateTime(2026, 12, 23)),
          now,
        ),
        'Due in 5 days',
      );
    });

    test('turnaround formats null, same day, whole, and fractional days', () {
      expect(LaundryFormatters.turnaround(null), '—');
      expect(LaundryFormatters.turnaround(0.0), 'Same day');
      expect(LaundryFormatters.turnaround(0.02), 'Same day');
      expect(LaundryFormatters.turnaround(2.0), '2d');
      expect(LaundryFormatters.turnaround(2.5), '2.5d');
    });

    test('itemCount and bagCount handle 0, 1, and many', () {
      expect(LaundryFormatters.itemCount(0), '0 items');
      expect(LaundryFormatters.itemCount(1), '1 item');
      expect(LaundryFormatters.itemCount(4), '4 items');
      expect(LaundryFormatters.bagCount(0), '0 bags');
      expect(LaundryFormatters.bagCount(1), '1 bag');
      expect(LaundryFormatters.bagCount(12), '12 bags');
    });

    test('suggestBagCode handles case-insensitive collisions', () {
      expect(
        LaundryFormatters.suggestBagCode(
          0,
          usedCodes: const ['bag-001', ' BAG-002 '],
        ),
        'BAG-003',
      );
    });

    test('date format helpers output concise expected strings', () {
      final dt = DateTime(2026, 12, 18, 14, 30);
      expect(LaundryFormatters.shortDate(dt), '18 Dec');
      expect(LaundryFormatters.fullDate(dt), '18 Dec 2026');
      expect(LaundryFormatters.monthYear(dt), 'December 2026');
      expect(LaundryFormatters.shortMonth(dt), 'Dec');
      expect(LaundryFormatters.time(dt), '2:30 PM');
      expect(LaundryFormatters.dateTime(dt), contains('18 Dec'));
    });
  });
}
