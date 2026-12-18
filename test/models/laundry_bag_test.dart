import 'package:flutter_test/flutter_test.dart';
import 'package:laundrylog/models/laundry_bag.dart';
import 'package:laundrylog/models/laundry_status.dart';

import '../helpers/test_fakes.dart';

void main() {
  group('LaundryBag', () {
    test('totalItemCount sums garment quantities across rows', () {
      final bag = makeBag(items: [
        makeItem(itemType: 'Shirt', count: 3, color: 'White'),
        makeItem(itemType: 'Jeans', count: 2, color: 'Blue'),
        makeItem(itemType: 'Socks', count: 4, color: 'Black'),
      ]);
      expect(bag.totalItemCount, 9);
    });

    test('totalItemCount is 0 when bag has no items', () {
      final bag = makeBag(items: []);
      expect(bag.totalItemCount, 0);
    });

    test('distinctColors deduplicates case-insensitively preserving order', () {
      final bag = makeBag(items: [
        makeItem(color: 'White'),
        makeItem(color: 'white'),
        makeItem(color: 'Navy'),
        makeItem(color: 'Black'),
        makeItem(color: 'NAVY'),
      ]);
      expect(bag.distinctColors, ['White', 'Navy', 'Black']);
    });

    test('isOverdueAt compares dates without time-of-day false positives', () {
      final dueToday = makeBag(
        expectedReturnDate: DateTime(2026, 12, 18, 8, 0),
        status: LaundryStatus.washing,
      );
      expect(dueToday.isOverdueAt(DateTime(2026, 12, 18, 23, 59)), isFalse);
      expect(dueToday.isOverdueAt(DateTime(2026, 12, 19, 0, 1)), isTrue);
    });

    test('collected bags are never overdue', () {
      final bag = makeBag(
        expectedReturnDate: DateTime(2026, 12, 1),
        status: LaundryStatus.collected,
        collectedDate: DateTime(2026, 12, 10),
      );
      expect(bag.isOverdueAt(kTestNow), isFalse);
      expect(bag.overdueDaysAt(kTestNow), 0);
    });

    test('overdueDaysAt returns whole days late', () {
      final bag = makeBag(
        expectedReturnDate: DateTime(2026, 12, 15),
        status: LaundryStatus.ready,
      );
      expect(bag.overdueDaysAt(DateTime(2026, 12, 18)), 3);
      expect(bag.overdueDaysAt(DateTime(2026, 12, 15)), 0);
    });

    test('daysUntilDueAt returns positive, zero, and negative values', () {
      final bag = makeBag(expectedReturnDate: DateTime(2026, 12, 20));
      expect(bag.daysUntilDueAt(DateTime(2026, 12, 18)), 2);
      expect(bag.daysUntilDueAt(DateTime(2026, 12, 20)), 0);
      expect(bag.daysUntilDueAt(DateTime(2026, 12, 23)), -3);
    });

    test('turnaroundDays is null until collected', () {
      final active = makeBag(status: LaundryStatus.ready);
      expect(active.turnaroundDays, isNull);
    });

    test('turnaroundDays computes days between drop-off and collection', () {
      final done = makeBag(
        dropOffDate: DateTime(2026, 12, 10),
        collectedDate: DateTime(2026, 12, 13),
        status: LaundryStatus.collected,
      );
      expect(done.turnaroundDays, 3.0);
    });

    test('turnaroundDays clamps negative difference to zero', () {
      final weird = makeBag(
        dropOffDate: DateTime(2026, 12, 10),
        collectedDate: DateTime(2026, 12, 8),
        status: LaundryStatus.collected,
      );
      expect(weird.turnaroundDays, 0.0);
    });

    test('elapsedDaysAt uses collectedDate when done else now', () {
      final active = makeBag(dropOffDate: DateTime(2026, 12, 14));
      expect(active.elapsedDaysAt(DateTime(2026, 12, 18)), 4);

      final done = makeBag(
        dropOffDate: DateTime(2026, 12, 14),
        collectedDate: DateTime(2026, 12, 16),
        status: LaundryStatus.collected,
      );
      expect(done.elapsedDaysAt(DateTime(2026, 12, 25)), 2);
    });

    test('elapsedDaysAt clamps to zero if dropOff is in the future', () {
      final future = makeBag(dropOffDate: DateTime(2026, 12, 25));
      expect(future.elapsedDaysAt(DateTime(2026, 12, 18)), 0);
    });

    test('costPerItem divides evenly and guards zero items', () {
      final bag = makeBag(cost: 150, items: [makeItem(count: 6)]);
      expect(bag.costPerItem, 25.0);

      final empty = makeBag(cost: 100, items: []);
      expect(empty.costPerItem, 0.0);
    });

    test('duplicateAsNew clears ids, resets status to queued, and shifts dates',
        () {
      final original = makeBag(
        id: 12,
        bagCode: 'BAG-012',
        title: 'Gym Clothes',
        vendorName: 'Campus Wash',
        status: LaundryStatus.collected,
        collectedDate: DateTime(2026, 12, 12),
        cost: 85,
        notes: 'Quick dry',
        items: [makeItem(id: 99, bagId: 12, itemType: 'Shorts', count: 2)],
      );
      final dup = original.duplicateAsNew(
        newBagCode: 'BAG-013',
        now: DateTime(2026, 12, 18, 11, 0),
        turnaroundDays: 3,
        reminderHour: 10,
        reminderMinute: 30,
      );
      expect(dup.id, isNull);
      expect(dup.bagCode, 'BAG-013');
      expect(dup.title, 'Gym Clothes');
      expect(dup.vendorName, 'Campus Wash');
      expect(dup.status, LaundryStatus.queued);
      expect(dup.collectedDate, isNull);
      expect(dup.dropOffDate, DateTime(2026, 12, 18));
      expect(dup.expectedReturnDate, DateTime(2026, 12, 21));
      expect(dup.reminderTime, DateTime(2026, 12, 21, 10, 30));
      expect(dup.items.single.id, isNull);
      expect(dup.items.single.bagId, isNull);
      expect(dup.items.single.itemType, 'Shorts');
    });

    test('duplicateAsNew omits reminderTime when reminderEnabled is false', () {
      final original = makeBag(reminderEnabled: false);
      final dup = original.duplicateAsNew(
        newBagCode: 'BAG-002',
        now: kTestNow,
        turnaroundDays: 2,
      );
      expect(dup.reminderEnabled, isFalse);
      expect(dup.reminderTime, isNull);
    });

    test('toMap and fromMap round-trip all persisted fields', () {
      final bag = makeBag(
        id: 5,
        bagCode: 'BAG-005',
        title: 'Winter Hoodies',
        vendorName: 'Main Gate Laundry',
        dropOffDate: DateTime(2026, 12, 10, 9, 0),
        expectedReturnDate: DateTime(2026, 12, 13, 18, 0),
        collectedDate: DateTime(2026, 12, 13, 19, 0),
        status: LaundryStatus.collected,
        cost: 240.5,
        notes: 'Hang dry',
        reminderEnabled: false,
      );
      final restored = LaundryBag.fromMap(bag.toMap());
      expect(restored.id, 5);
      expect(restored.bagCode, 'BAG-005');
      expect(restored.title, 'Winter Hoodies');
      expect(restored.vendorName, 'Main Gate Laundry');
      expect(restored.status, LaundryStatus.collected);
      expect(restored.cost, 240.5);
      expect(restored.notes, 'Hang dry');
      expect(restored.reminderEnabled, isFalse);
      expect(restored.collectedDate, bag.collectedDate);
    });

    test('copyWith clears nullable fields accurately', () {
      final bag = makeBag(
        id: 2,
        vendorName: 'Dhobi',
        notes: 'Note',
        collectedDate: kTestNow,
        reminderTime: kTestNow,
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

    test('toString mentions key identifiers', () {
      final bag = makeBag(id: 3, bagCode: 'BAG-003', title: 'Towels');
      expect(bag.toString(), contains('BAG-003'));
      expect(bag.toString(), contains('Towels'));
    });
  });
}
