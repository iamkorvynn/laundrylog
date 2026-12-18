import 'package:flutter_test/flutter_test.dart';
import 'package:laundrylog/core/bag_filter.dart';
import 'package:laundrylog/models/laundry_status.dart';

import '../helpers/test_fakes.dart';

void main() {
  final now = DateTime(2026, 12, 18);
  final sample = [
    makeBag(
      id: 1,
      bagCode: 'BAG-001',
      title: 'Monday Cottons',
      vendorName: 'Block A Dhobi',
      dropOffDate: DateTime(2026, 12, 15),
      expectedReturnDate: DateTime(2026, 12, 16), // overdue
      status: LaundryStatus.washing,
      cost: 180,
      items: [makeItem(itemType: 'Shirt', count: 4, color: 'White')],
    ),
    makeBag(
      id: 2,
      bagCode: 'BAG-002',
      title: 'Winter Hoodies',
      vendorName: 'Campus Wash',
      dropOffDate: DateTime(2026, 12, 17),
      expectedReturnDate: DateTime(2026, 12, 19),
      status: LaundryStatus.queued,
      cost: 250,
      notes: 'Cold cycle only',
      items: [makeItem(itemType: 'Hoodie', count: 2, color: 'Black')],
    ),
    makeBag(
      id: 3,
      bagCode: 'BAG-003',
      title: 'Hostel Bedsheets',
      vendorName: 'Block B Dhobi',
      dropOffDate: DateTime(2026, 12, 16),
      expectedReturnDate: DateTime(2026, 12, 18),
      status: LaundryStatus.ready,
      cost: 100,
      items: [
        makeItem(itemType: 'Bedsheet', count: 2, color: 'Blue', notes: 'Pressed'),
      ],
    ),
    makeBag(
      id: 4,
      bagCode: 'BAG-004',
      title: 'November Jeans',
      vendorName: 'Campus Wash',
      dropOffDate: DateTime(2026, 11, 20),
      expectedReturnDate: DateTime(2026, 11, 23),
      collectedDate: DateTime(2026, 11, 23),
      status: LaundryStatus.collected,
      cost: 90,
      items: [makeItem(itemType: 'Jeans', count: 3, color: 'Indigo')],
    ),
    makeBag(
      id: 5,
      bagCode: 'BAG-005',
      title: 'August Towels',
      vendorName: 'Block A Dhobi',
      dropOffDate: DateTime(2026, 8, 10),
      expectedReturnDate: DateTime(2026, 8, 12),
      collectedDate: DateTime(2026, 8, 12),
      status: LaundryStatus.collected,
      cost: 60,
      items: [makeItem(itemType: 'Towel', count: 1, color: 'Green')],
    ),
  ];

  group('BagStatusFilter', () {
    test('labels are populated for every option', () {
      for (final f in BagStatusFilter.values) {
        expect(f.label.isNotEmpty, isTrue);
      }
    });

    test('filters queued, washing, ready, overdue, collected, and all', () {
      expect(
        sample.where((b) => BagStatusFilter.all.matches(b, now)).length,
        5,
      );
      expect(
        sample.where((b) => BagStatusFilter.queued.matches(b, now)).map((b) => b.id),
        [2],
      );
      expect(
        sample.where((b) => BagStatusFilter.washing.matches(b, now)).map((b) => b.id),
        [1],
      );
      expect(
        sample.where((b) => BagStatusFilter.ready.matches(b, now)).map((b) => b.id),
        [3],
      );
      expect(
        sample.where((b) => BagStatusFilter.overdue.matches(b, now)).map((b) => b.id),
        [1],
      );
      expect(
        sample.where((b) => BagStatusFilter.collected.matches(b, now)).map((b) => b.id),
        [4, 5],
      );
    });
  });

  group('BagDateFilter', () {
    test('filters thisMonth, lastMonth, last90Days, and allTime', () {
      expect(
        BagQueryEngine.apply(
          bags: sample,
          now: now,
          dateFilter: BagDateFilter.allTime,
        ).length,
        5,
      );
      expect(
        BagQueryEngine.apply(
          bags: sample,
          now: now,
          dateFilter: BagDateFilter.thisMonth,
        ).map((b) => b.id).toSet(),
        {1, 2, 3},
      );
      expect(
        BagQueryEngine.apply(
          bags: sample,
          now: now,
          dateFilter: BagDateFilter.lastMonth,
        ).map((b) => b.id),
        [4],
      );
      expect(
        BagQueryEngine.apply(
          bags: sample,
          now: now,
          dateFilter: BagDateFilter.last90Days,
        ).map((b) => b.id).toSet(),
        {1, 2, 3, 4},
      );
    });
  });

  group('BagQueryEngine.matchesQuery', () {
    test('matches title, code, vendor, notes, status, item type, colour, and item note',
        () {
      expect(BagQueryEngine.matchesQuery(sample[0], ''), isTrue);
      expect(BagQueryEngine.matchesQuery(sample[0], 'monday'), isTrue);
      expect(BagQueryEngine.matchesQuery(sample[0], 'bag-001'), isTrue);
      expect(BagQueryEngine.matchesQuery(sample[0], 'block a'), isTrue);
      expect(BagQueryEngine.matchesQuery(sample[1], 'cold cycle'), isTrue);
      expect(BagQueryEngine.matchesQuery(sample[2], 'ready'), isTrue);
      expect(BagQueryEngine.matchesQuery(sample[2], 'bedsheet'), isTrue);
      expect(BagQueryEngine.matchesQuery(sample[3], 'indigo'), isTrue);
      expect(BagQueryEngine.matchesQuery(sample[2], 'pressed'), isTrue);
      expect(BagQueryEngine.matchesQuery(sample[0], 'nonexistent'), isFalse);
    });
  });

  group('BagQueryEngine.apply sorting and activeOnly', () {
    test('activeOnly hides collected bags unless collected filter selected', () {
      final active = BagQueryEngine.apply(
        bags: sample,
        now: now,
        activeOnly: true,
      );
      expect(active.every((b) => b.status.isActive), isTrue);
      expect(active.length, 3);

      final collected = BagQueryEngine.apply(
        bags: sample,
        now: now,
        activeOnly: true,
        statusFilter: BagStatusFilter.collected,
      );
      expect(collected.length, 2);
    });

    test('supports all sort options deterministically', () {
      expect(
        BagQueryEngine.apply(
          bags: sample,
          now: now,
          sort: BagSortOption.newestDropOff,
        ).first.id,
        2,
      );
      expect(
        BagQueryEngine.apply(
          bags: sample,
          now: now,
          sort: BagSortOption.oldestDropOff,
        ).first.id,
        5,
      );
      expect(
        BagQueryEngine.apply(
          bags: sample,
          now: now,
          sort: BagSortOption.dueSoonest,
          activeOnly: true,
        ).map((b) => b.id),
        [1, 3, 2],
      );
      expect(
        BagQueryEngine.apply(
          bags: sample,
          now: now,
          sort: BagSortOption.highestCost,
        ).first.id,
        2,
      );
      expect(
        BagQueryEngine.apply(
          bags: sample,
          now: now,
          sort: BagSortOption.lowestCost,
        ).first.id,
        5,
      );
      expect(
        BagQueryEngine.apply(
          bags: sample,
          now: now,
          sort: BagSortOption.mostItems,
        ).first.id,
        1,
      );
      expect(
        BagQueryEngine.apply(
          bags: sample,
          now: now,
          sort: BagSortOption.pipelineStage,
        ).map((b) => b.id),
        [2, 1, 3, 5, 4],
      );
    });

    test('does not mutate source list', () {
      final before = sample.map((b) => b.id).toList();
      BagQueryEngine.apply(
        bags: sample,
        now: now,
        sort: BagSortOption.highestCost,
      );
      expect(sample.map((b) => b.id).toList(), before);
    });

    test('all sort option labels are non-empty', () {
      for (final s in BagSortOption.values) {
        expect(s.label.isNotEmpty, isTrue);
      }
    });
  });

  group('BagQueryEngine.groupByMonth', () {
    test('groups newest month first using collectedDate fallback', () {
      final grouped = BagQueryEngine.groupByMonth(sample);
      expect(grouped.keys.toList(), [
        DateTime(2026, 12),
        DateTime(2026, 11),
        DateTime(2026, 8),
      ]);
      expect(grouped[DateTime(2026, 12)]!.length, 3);
      expect(grouped[DateTime(2026, 11)]!.length, 1);
      expect(grouped[DateTime(2026, 8)]!.length, 1);
    });

    test('returns empty map for empty input', () {
      expect(BagQueryEngine.groupByMonth([]), isEmpty);
    });
  });
}
