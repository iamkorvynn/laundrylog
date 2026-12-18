import 'package:flutter_test/flutter_test.dart';
import 'package:laundrylog/core/validators.dart';

void main() {
  group('LaundryValidators boundary cases', () {
    test('validateTitle accepts exact min (2) and max (60) lengths', () {
      expect(LaundryValidators.validateTitle('Ab'), isNull);
      expect(
        LaundryValidators.validateTitle('A' * LaundryValidators.maxTitleLength),
        isNull,
      );
      expect(
        LaundryValidators.validateTitle(
          'A' * (LaundryValidators.maxTitleLength + 1),
        ),
        isNotNull,
      );
    });

    test('validateBagCode accepts slashes, hashes, underscores, dashes, spaces', () {
      expect(LaundryValidators.validateBagCode('B-12_A #3/4'), isNull);
    });

    test('validateBagCode accepts exact max length and rejects +1', () {
      expect(
        LaundryValidators.validateBagCode('B' * LaundryValidators.maxCodeLength),
        isNull,
      );
      expect(
        LaundryValidators.validateBagCode(
          'B' * (LaundryValidators.maxCodeLength + 1),
        ),
        isNotNull,
      );
    });

    test('validateVendor accepts null, empty, and max length', () {
      expect(LaundryValidators.validateVendor(null), isNull);
      expect(LaundryValidators.validateVendor('   '), isNull);
      expect(
        LaundryValidators.validateVendor('V' * LaundryValidators.maxVendorLength),
        isNull,
      );
      expect(
        LaundryValidators.validateVendor(
          'V' * (LaundryValidators.maxVendorLength + 1),
        ),
        isNotNull,
      );
    });

    test('validateCost allows comma-formatted numbers and rejects NaN/Infinity', () {
      expect(LaundryValidators.validateCost('1,250.50'), isNull);
      expect(LaundryValidators.validateCost('Infinity'), isNotNull);
      expect(LaundryValidators.validateCost('NaN'), isNotNull);
      expect(LaundryValidators.validateCost('100000'), isNull);
      expect(LaundryValidators.validateCost('100000.01'), isNotNull);
    });

    test('parseCost clamps overflowing costs and ignores garbage', () {
      expect(LaundryValidators.parseCost('1,500'), 1500.0);
      expect(LaundryValidators.parseCost('99999999'), LaundryValidators.maxCost);
      expect(LaundryValidators.parseCost('-50'), 0.0);
      expect(LaundryValidators.parseCost('NaN'), 0.0);
      expect(LaundryValidators.parseCost('Infinity'), 0.0);
      expect(LaundryValidators.parseCost(null), 0.0);
    });

    test('validateDateOrder ignores time-of-day on the same date', () {
      final drop = DateTime(2026, 12, 18, 22, 0);
      final ret = DateTime(2026, 12, 18, 6, 0);
      expect(LaundryValidators.validateDateOrder(drop, ret), isNull);
    });

    test('validateNotes allows null/empty and exact max length', () {
      expect(LaundryValidators.validateNotes(null), isNull);
      expect(LaundryValidators.validateNotes(''), isNull);
      expect(
        LaundryValidators.validateNotes('N' * LaundryValidators.maxNotesLength),
        isNull,
      );
      expect(
        LaundryValidators.validateNotes(
          'N' * (LaundryValidators.maxNotesLength + 1),
        ),
        isNotNull,
      );
    });

    test('validateItemType and validateItemColor enforce max lengths', () {
      expect(
        LaundryValidators.validateItemType(
          'T' * LaundryValidators.maxItemTypeLength,
        ),
        isNull,
      );
      expect(
        LaundryValidators.validateItemType(
          'T' * (LaundryValidators.maxItemTypeLength + 1),
        ),
        isNotNull,
      );
      expect(
        LaundryValidators.validateItemColor(
          'C' * LaundryValidators.maxColorLength,
        ),
        isNull,
      );
      expect(
        LaundryValidators.validateItemColor(
          'C' * (LaundryValidators.maxColorLength + 1),
        ),
        isNotNull,
      );
    });

    test('validateItemCount and validateTurnaroundDays accept exact bounds', () {
      expect(
        LaundryValidators.validateItemCount(LaundryValidators.minItemCount),
        isNull,
      );
      expect(
        LaundryValidators.validateItemCount(LaundryValidators.maxItemCount),
        isNull,
      );
      expect(LaundryValidators.validateItemCount(0), isNotNull);
      expect(
        LaundryValidators.validateItemCount(LaundryValidators.maxItemCount + 1),
        isNotNull,
      );
      expect(
        LaundryValidators.validateTurnaroundDays(
          LaundryValidators.minTurnaroundDays,
        ),
        isNull,
      );
      expect(
        LaundryValidators.validateTurnaroundDays(
          LaundryValidators.maxTurnaroundDays,
        ),
        isNull,
      );
      expect(LaundryValidators.validateTurnaroundDays(0), isNotNull);
      expect(
        LaundryValidators.validateTurnaroundDays(
          LaundryValidators.maxTurnaroundDays + 1,
        ),
        isNotNull,
      );
    });
  });
}
