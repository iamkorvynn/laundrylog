import 'package:flutter_test/flutter_test.dart';
import 'package:laundrylog/core/validators.dart';

void main() {
  group('LaundryValidators.validateTitle', () {
    test('rejects null, empty, and whitespace', () {
      expect(LaundryValidators.validateTitle(null), isNotNull);
      expect(LaundryValidators.validateTitle(''), isNotNull);
      expect(LaundryValidators.validateTitle('   '), isNotNull);
    });

    test('rejects single character title', () {
      expect(LaundryValidators.validateTitle('A'), isNotNull);
    });

    test('accepts two character title and normal hostel labels', () {
      expect(LaundryValidators.validateTitle('AB'), isNull);
      expect(LaundryValidators.validateTitle('Weekly cottons'), isNull);
      expect(LaundryValidators.validateTitle('Hostel B-204 Sheets'), isNull);
    });

    test('rejects title exceeding max length', () {
      final tooLong = 'a' * (LaundryValidators.maxTitleLength + 1);
      expect(LaundryValidators.validateTitle(tooLong), isNotNull);
    });

    test('accepts title at exact max length', () {
      final exact = 'a' * LaundryValidators.maxTitleLength;
      expect(LaundryValidators.validateTitle(exact), isNull);
    });
  });

  group('LaundryValidators.validateBagCode', () {
    test('rejects empty or null codes', () {
      expect(LaundryValidators.validateBagCode(null), isNotNull);
      expect(LaundryValidators.validateBagCode('  '), isNotNull);
    });

    test('accepts alphanumeric tags with -, _, #, /, space', () {
      for (final code in ['BAG-001', 'B_12', '#42', 'A/204', 'Room 101']) {
        expect(LaundryValidators.validateBagCode(code), isNull, reason: code);
      }
    });

    test('rejects special symbols', () {
      for (final code in ['BAG@1', 'BAG\$1', 'BAG!1', 'BAG*1']) {
        expect(LaundryValidators.validateBagCode(code), isNotNull,
            reason: code);
      }
    });

    test('enforces max length', () {
      expect(
        LaundryValidators.validateBagCode(
          'X' * LaundryValidators.maxCodeLength,
        ),
        isNull,
      );
      expect(
        LaundryValidators.validateBagCode(
          'X' * (LaundryValidators.maxCodeLength + 1),
        ),
        isNotNull,
      );
    });
  });

  group('LaundryValidators.validateVendor', () {
    test('allows null and empty', () {
      expect(LaundryValidators.validateVendor(null), isNull);
      expect(LaundryValidators.validateVendor(''), isNull);
    });

    test('accepts valid vendor names up to limit', () {
      expect(LaundryValidators.validateVendor('Block B Dhobi'), isNull);
      expect(
        LaundryValidators.validateVendor('V' * LaundryValidators.maxVendorLength),
        isNull,
      );
    });

    test('rejects overly long vendor names', () {
      expect(
        LaundryValidators.validateVendor(
          'V' * (LaundryValidators.maxVendorLength + 1),
        ),
        isNotNull,
      );
    });
  });

  group('LaundryValidators.validateCost and parseCost', () {
    test('allows empty optional cost', () {
      expect(LaundryValidators.validateCost(null), isNull);
      expect(LaundryValidators.validateCost(''), isNull);
      expect(LaundryValidators.parseCost(''), 0.0);
    });

    test('accepts valid integer, decimal, and comma-formatted amounts', () {
      expect(LaundryValidators.validateCost('0'), isNull);
      expect(LaundryValidators.validateCost('120'), isNull);
      expect(LaundryValidators.validateCost('145.50'), isNull);
      expect(LaundryValidators.validateCost('1,250.75'), isNull);
      expect(LaundryValidators.parseCost('1,250.75'), 1250.75);
    });

    test('rejects invalid, NaN, infinite, negative, and huge costs', () {
      expect(LaundryValidators.validateCost('abc'), isNotNull);
      expect(LaundryValidators.validateCost('NaN'), isNotNull);
      expect(LaundryValidators.validateCost('Infinity'), isNotNull);
      expect(LaundryValidators.validateCost('-1'), isNotNull);
      expect(LaundryValidators.validateCost('100000.01'), isNotNull);
    });

    test('parseCost clamps invalid, negative, and over-max values', () {
      expect(LaundryValidators.parseCost('bad'), 0.0);
      expect(LaundryValidators.parseCost('-50'), 0.0);
      expect(LaundryValidators.parseCost('NaN'), 0.0);
      expect(LaundryValidators.parseCost('Infinity'), 0.0);
      expect(
        LaundryValidators.parseCost('500000'),
        LaundryValidators.maxCost,
      );
    });
  });

  group('LaundryValidators.validateDateOrder', () {
    test('accepts same-day return regardless of time', () {
      expect(
        LaundryValidators.validateDateOrder(
          DateTime(2026, 12, 18, 22, 0),
          DateTime(2026, 12, 18, 8, 0),
        ),
        isNull,
      );
    });

    test('accepts return date after drop-off date', () {
      expect(
        LaundryValidators.validateDateOrder(
          DateTime(2026, 12, 18),
          DateTime(2026, 12, 20),
        ),
        isNull,
      );
    });

    test('rejects return date before drop-off date', () {
      expect(
        LaundryValidators.validateDateOrder(
          DateTime(2026, 12, 18),
          DateTime(2026, 12, 17),
        ),
        isNotNull,
      );
    });
  });

  group('LaundryValidators notes, items, and turnaround', () {
    test('validateNotes allows empty and enforces max length', () {
      expect(LaundryValidators.validateNotes(null), isNull);
      expect(
        LaundryValidators.validateNotes('n' * LaundryValidators.maxNotesLength),
        isNull,
      );
      expect(
        LaundryValidators.validateNotes(
          'n' * (LaundryValidators.maxNotesLength + 1),
        ),
        isNotNull,
      );
    });

    test('validateItemType checks required and max length', () {
      expect(LaundryValidators.validateItemType(''), isNotNull);
      expect(LaundryValidators.validateItemType('Shirt'), isNull);
      expect(
        LaundryValidators.validateItemType(
          't' * (LaundryValidators.maxItemTypeLength + 1),
        ),
        isNotNull,
      );
    });

    test('validateItemColor checks required and max length', () {
      expect(LaundryValidators.validateItemColor('  '), isNotNull);
      expect(LaundryValidators.validateItemColor('Navy'), isNull);
      expect(
        LaundryValidators.validateItemColor(
          'c' * (LaundryValidators.maxColorLength + 1),
        ),
        isNotNull,
      );
    });

    test('validateItemCount enforces 1..200 bounds', () {
      expect(LaundryValidators.validateItemCount(0), isNotNull);
      expect(LaundryValidators.validateItemCount(-3), isNotNull);
      expect(LaundryValidators.validateItemCount(1), isNull);
      expect(LaundryValidators.validateItemCount(200), isNull);
      expect(LaundryValidators.validateItemCount(201), isNotNull);
    });

    test('validateTurnaroundDays enforces 1..30 bounds', () {
      expect(LaundryValidators.validateTurnaroundDays(0), isNotNull);
      expect(LaundryValidators.validateTurnaroundDays(1), isNull);
      expect(LaundryValidators.validateTurnaroundDays(30), isNull);
      expect(LaundryValidators.validateTurnaroundDays(31), isNotNull);
    });
  });
}
