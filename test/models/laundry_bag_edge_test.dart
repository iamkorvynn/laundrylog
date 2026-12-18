import 'package:flutter_test/flutter_test.dart';
import 'package:laundrylog/models/laundry_bag.dart';
import 'package:laundrylog/models/laundry_status.dart';

import '../helpers/test_fakes.dart';

void main() {
  group('LaundryBag edge cases', () {
    test('distinctColors preserves order and ignores case/whitespace duplicates', () {
      final bag = makeBag(
        items: [
          makeItem(color: ' White '),
          makeItem(color: 'white'),
          makeItem(color: 'NAVY'),
          makeItem(color: 'navy '),
          makeItem(color: '  '),
          makeItem(color: 'Black'),
        ],
      );
      expect(bag.distinctColors, ['White', 'NAVY', 'Black']);
    });

    test('overdue comparison ignores time-of-day on the same calendar date', () {
      final dueLate = DateTime(2026, 12, 18, 23, 59);
      final nowEarly = DateTime(2026, 12, 18, 0, 1);
      final bag = makeBag(
        expectedReturnDate: dueLate,
        status: LaundryStatus.washing,
      );
      expect(bag.isOverdueAt(nowEarly), isFalse);
      expect(bag.overdueDaysAt(nowEarly), 0);
      expect(bag.daysUntilDueAt(nowEarly), 0);
    });

    test('collected bag is never overdue even far past expected return date', () {
      final bag = makeBag(
        expectedReturnDate: DateTime(2025, 1, 1),
        collectedDate: DateTime(2025, 1, 10),
        status: LaundryStatus.collected,
      );
      expect(bag.isOverdueAt(DateTime(2026, 12, 18)), isFalse);
      expect(bag.overdueDaysAt(DateTime(2026, 12, 18)), 0);
    });

    test('turnaroundDays clamps negative collected dates to 0', () {
      final bag = makeBag(
        dropOffDate: DateTime(2026, 12, 18),
        collectedDate: DateTime(2026, 12, 15),
        status: LaundryStatus.collected,
      );
      expect(bag.turnaroundDays, 0.0);
    });

    test('elapsedDaysAt clamps to 0 if drop-off is in the future', () {
      final bag = makeBag(dropOffDate: DateTime(2026, 12, 25));
      expect(bag.elapsedDaysAt(DateTime(2026, 12, 18)), 0);
    });

    test('elapsedDaysAt stops counting once collectedDate is set', () {
      final bag = makeBag(
        dropOffDate: DateTime(2026, 12, 1),
        collectedDate: DateTime(2026, 12, 4),
        status: LaundryStatus.collected,
      );
      expect(bag.elapsedDaysAt(DateTime(2026, 12, 30)), 3);
    });

    test('costPerItem returns 0 when bag has no items', () {
      final bag = makeBag(cost: 250, items: const []);
      expect(bag.totalItemCount, 0);
      expect(bag.costPerItem, 0.0);
    });

    test('duplicateAsNew strips item ids and bagIds and sets queued status', () {
      final original = makeBag(
        id: 12,
        bagCode: 'BAG-012',
        status: LaundryStatus.collected,
        collectedDate: DateTime(2026, 12, 15),
        reminderEnabled: true,
        items: [
          makeItem(id: 99, bagId: 12, itemType: 'Bedsheet', count: 1, color: 'Blue'),
        ],
      );
      final dup = original.duplicateAsNew(
        newBagCode: 'BAG-013',
        now: DateTime(2026, 12, 18, 11, 0),
        turnaroundDays: 3,
        reminderHour: 18,
        reminderMinute: 30,
      );
      expect(dup.id, isNull);
      expect(dup.bagCode, 'BAG-013');
      expect(dup.status, LaundryStatus.queued);
      expect(dup.collectedDate, isNull);
      expect(dup.expectedReturnDate, DateTime(2026, 12, 21));
      expect(dup.reminderTime, DateTime(2026, 12, 21, 18, 30));
      expect(dup.items.single.id, isNull);
      expect(dup.items.single.bagId, isNull);
    });

    test('duplicateAsNew sets null reminderTime when reminderEnabled is false', () {
      final original = makeBag(reminderEnabled: false);
      final dup = original.duplicateAsNew(
        newBagCode: 'BAG-099',
        now: kTestNow,
        turnaroundDays: 2,
      );
      expect(dup.reminderEnabled, isFalse);
      expect(dup.reminderTime, isNull);
    });

    test('copyWith clear flags erase nullable properties', () {
      final bag = makeBag(
        id: 5,
        vendorName: 'Campus Dhobi',
        notes: 'Fragile',
        collectedDate: DateTime(2026, 12, 18),
        reminderTime: DateTime(2026, 12, 19, 9, 0),
      );
      final cleared = bag.copyWith(
        clearId: true,
        clearVendorName: true,
        clearNotes: true,
        clearCollectedDate: true,
        clearReminderTime: true,
      );
      expect(cleared.id, isNull);
      expect(cleared.vendorName, isNull);
      expect(cleared.notes, isNull);
      expect(cleared.collectedDate, isNull);
      expect(cleared.reminderTime, isNull);
    });

    test('toMap trims bagCode, title, vendorName, and notes', () {
      final bag = makeBag(
        bagCode: ' BAG-77 ',
        title: ' Winter Wear ',
        vendorName: '   ',
        notes: '  Cold wash  ',
      );
      final map = bag.toMap();
      expect(map['bag_code'], 'BAG-77');
      expect(map['title'], 'Winter Wear');
      expect(map['vendor_name'], isNull);
      expect(map['notes'], 'Cold wash');
    });

    test('fromMap falls back cleanly on missing dates and numeric cost', () {
      final bag = LaundryBag.fromMap(const {
        'bag_code': 'B-1',
        'title': 'Fallback',
        'cost': 95,
        'reminder_enabled': 1,
      });
      expect(bag.cost, 95.0);
      expect(bag.reminderEnabled, isTrue);
      expect(bag.status, LaundryStatus.queued);
    });

    test('toString includes bagCode, title, and status name', () {
      final text = makeBag(bagCode: 'BAG-505', title: 'Hostel Towels').toString();
      expect(text, contains('BAG-505'));
      expect(text, contains('Hostel Towels'));
      expect(text, contains('queued'));
    });
  });
}
