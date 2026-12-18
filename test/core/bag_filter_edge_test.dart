import 'package:flutter_test/flutter_test.dart';
import 'package:laundrylog/core/bag_filter.dart';
import 'package:laundrylog/models/laundry_status.dart';

import '../helpers/test_fakes.dart';

void main() {
  final now = DateTime(2026, 12, 18);

  group('BagStatusFilter and BagDateFilter labels & matching', () {
    test('all filter enum labels are non-empty', () {
      for (final f in BagStatusFilter.values) {
        expect(f.label, isNotEmpty);
      }
      for (final d in BagDateFilter.values) {
        expect(d.label, isNotEmpty);
      }
      for (final s in BagSortOption.values) {
        expect(s.label, isNotEmpty);
      }
    });

    test('lastMonth handles January year rollover correctly', () {
      final janNow = DateTime(2027, 1, 10);
      final decBag = makeBag(
        dropOffDate: DateTime(2026, 12, 28),
        collectedDate: DateTime(2026, 12, 30),
        status: LaundryStatus.collected,
      );
      final novBag = makeBag(
        dropOffDate: DateTime(2026, 11, 20),
        collectedDate: DateTime(2026, 11, 22),
        status: LaundryStatus.collected,
      );
      expect(BagDateFilter.lastMonth.matches(decBag, janNow), isTrue);
      expect(BagDateFilter.lastMonth.matches(novBag, janNow), isFalse);
    });

    test('last90Days includes exact 90-day boundary and excludes 91 days', () {
      final exact90 = makeBag(dropOffDate: now.subtract(const Duration(days: 90)));
      final past91 = makeBag(dropOffDate: now.subtract(const Duration(days: 91)));
      expect(BagDateFilter.last90Days.matches(exact90, now), isTrue);
      expect(BagDateFilter.last90Days.matches(past91, now), isFalse);
    });

    test('matchesQuery searches bag notes, item notes, and status label', () {
      final bag = makeBag(
        title: 'Routine',
        bagCode: 'X1',
        status: LaundryStatus.washing,
        notes: 'Separate delicates',
        items: [makeItem(itemType: 'Shirt', color: 'Blue', notes: 'Stain sleeve')],
      );
      expect(BagQueryEngine.matchesQuery(bag, 'delicates'), isTrue);
      expect(BagQueryEngine.matchesQuery(bag, 'stain'), isTrue);
      expect(BagQueryEngine.matchesQuery(bag, 'washing'), isTrue);
      expect(BagQueryEngine.matchesQuery(bag, '   '), isTrue);
      expect(BagQueryEngine.matchesQuery(bag, 'nomatch'), isFalse);
    });

    test('activeOnly excludes collected unless statusFilter is collected', () {
      final bags = [
        makeBag(id: 1, status: LaundryStatus.queued),
        makeBag(id: 2, status: LaundryStatus.collected),
      ];
      expect(
        BagQueryEngine.apply(bags: bags, now: now, activeOnly: true)
            .map((b) => b.id),
        [1],
      );
      expect(
        BagQueryEngine.apply(
          bags: bags,
          now: now,
          activeOnly: true,
          statusFilter: BagStatusFilter.collected,
        ).map((b) => b.id),
        [2],
      );
    });

    test('apply does not mutate the caller list', () {
      final bags = [
        makeBag(id: 1, cost: 50),
        makeBag(id: 2, cost: 300),
      ];
      final sorted = BagQueryEngine.apply(
        bags: bags,
        now: now,
        sort: BagSortOption.highestCost,
      );
      expect(bags.map((b) => b.id), [1, 2]);
      expect(sorted.map((b) => b.id), [2, 1]);
    });

    test('compare tie-breaks by higher id when primary metric matches', () {
      final a = makeBag(id: 10, cost: 100);
      final b = makeBag(id: 25, cost: 100);
      expect(
        BagQueryEngine.compare(b, a, BagSortOption.highestCost, now),
        lessThan(0),
      );
    });

    test('pipelineStage orders queued -> washing -> ready -> collected', () {
      final bags = [
        makeBag(id: 4, status: LaundryStatus.collected),
        makeBag(id: 2, status: LaundryStatus.washing),
        makeBag(id: 3, status: LaundryStatus.ready),
        makeBag(id: 1, status: LaundryStatus.queued),
      ];
      final res = BagQueryEngine.apply(
        bags: bags,
        now: now,
        sort: BagSortOption.pipelineStage,
      );
      expect(res.map((b) => b.status), LaundryStatus.values);
    });

    test('groupByMonth returns empty map for empty input', () {
      expect(BagQueryEngine.groupByMonth(const []), isEmpty);
    });
  });
}
