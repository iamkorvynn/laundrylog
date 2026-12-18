import '../models/laundry_bag.dart';
import '../models/laundry_status.dart';

/// Filter chip options for the Bags list.
enum BagStatusFilter {
  all,
  queued,
  washing,
  ready,
  overdue,
  collected;

  String get label {
    switch (this) {
      case BagStatusFilter.all:
        return 'All';
      case BagStatusFilter.queued:
        return 'Queued';
      case BagStatusFilter.washing:
        return 'Washing';
      case BagStatusFilter.ready:
        return 'Ready';
      case BagStatusFilter.overdue:
        return 'Overdue';
      case BagStatusFilter.collected:
        return 'Collected';
    }
  }

  bool matches(LaundryBag bag, DateTime now) {
    switch (this) {
      case BagStatusFilter.all:
        return true;
      case BagStatusFilter.queued:
        return bag.status == LaundryStatus.queued;
      case BagStatusFilter.washing:
        return bag.status == LaundryStatus.washing;
      case BagStatusFilter.ready:
        return bag.status == LaundryStatus.ready;
      case BagStatusFilter.overdue:
        return bag.isOverdueAt(now);
      case BagStatusFilter.collected:
        return bag.status == LaundryStatus.collected;
    }
  }
}

/// Date-range filter options for History.
enum BagDateFilter {
  allTime,
  thisMonth,
  lastMonth,
  last90Days;

  String get label {
    switch (this) {
      case BagDateFilter.allTime:
        return 'All time';
      case BagDateFilter.thisMonth:
        return 'This month';
      case BagDateFilter.lastMonth:
        return 'Last month';
      case BagDateFilter.last90Days:
        return 'Last 90 days';
    }
  }

  bool matches(LaundryBag bag, DateTime now) {
    final date = bag.collectedDate ?? bag.dropOffDate;
    switch (this) {
      case BagDateFilter.allTime:
        return true;
      case BagDateFilter.thisMonth:
        return date.year == now.year && date.month == now.month;
      case BagDateFilter.lastMonth:
        final prev = DateTime(now.year, now.month - 1);
        return date.year == prev.year && date.month == prev.month;
      case BagDateFilter.last90Days:
        final cutoff = DateTime(now.year, now.month, now.day)
            .subtract(const Duration(days: 90));
        final day = DateTime(date.year, date.month, date.day);
        return !day.isBefore(cutoff);
    }
  }
}

/// Sort orders for bag lists.
enum BagSortOption {
  newestDropOff,
  oldestDropOff,
  dueSoonest,
  highestCost,
  lowestCost,
  mostItems,
  pipelineStage;

  String get label {
    switch (this) {
      case BagSortOption.newestDropOff:
        return 'Newest drop-off';
      case BagSortOption.oldestDropOff:
        return 'Oldest drop-off';
      case BagSortOption.dueSoonest:
        return 'Due soonest';
      case BagSortOption.highestCost:
        return 'Highest cost';
      case BagSortOption.lowestCost:
        return 'Lowest cost';
      case BagSortOption.mostItems:
        return 'Most items';
      case BagSortOption.pipelineStage:
        return 'Pipeline stage';
    }
  }
}

/// Pure filtering, searching, sorting, and grouping helpers for laundry bags.
abstract final class BagQueryEngine {
  /// Returns true if [bag] matches the free-text [query].
  static bool matchesQuery(LaundryBag bag, String query) {
    final q = query.trim().toLowerCase();
    if (q.isEmpty) return true;
    if (bag.title.toLowerCase().contains(q)) return true;
    if (bag.bagCode.toLowerCase().contains(q)) return true;
    if ((bag.vendorName ?? '').toLowerCase().contains(q)) return true;
    if ((bag.notes ?? '').toLowerCase().contains(q)) return true;
    if (bag.status.label.toLowerCase().contains(q)) return true;
    for (final item in bag.items) {
      if (item.itemType.toLowerCase().contains(q)) return true;
      if (item.color.toLowerCase().contains(q)) return true;
      if ((item.notes ?? '').toLowerCase().contains(q)) return true;
    }
    return false;
  }

  /// Filters and sorts [bags] without mutating the source list.
  static List<LaundryBag> apply({
    required List<LaundryBag> bags,
    required DateTime now,
    String query = '',
    BagStatusFilter statusFilter = BagStatusFilter.all,
    BagDateFilter dateFilter = BagDateFilter.allTime,
    BagSortOption sort = BagSortOption.newestDropOff,
    bool activeOnly = false,
  }) {
    final filtered = bags.where((bag) {
      if (activeOnly && statusFilter != BagStatusFilter.collected) {
        if (!bag.status.isActive) return false;
      }
      if (!statusFilter.matches(bag, now)) return false;
      if (!dateFilter.matches(bag, now)) return false;
      if (!matchesQuery(bag, query)) return false;
      return true;
    }).toList();

    filtered.sort((a, b) => compare(a, b, sort, now));
    return filtered;
  }

  /// Compares two bags according to [sort] with deterministic tie-breakers.
  static int compare(
    LaundryBag a,
    LaundryBag b,
    BagSortOption sort,
    DateTime now,
  ) {
    int primary;
    switch (sort) {
      case BagSortOption.newestDropOff:
        primary = b.dropOffDate.compareTo(a.dropOffDate);
      case BagSortOption.oldestDropOff:
        primary = a.dropOffDate.compareTo(b.dropOffDate);
      case BagSortOption.dueSoonest:
        final aOver = a.isOverdueAt(now) ? 0 : 1;
        final bOver = b.isOverdueAt(now) ? 0 : 1;
        primary = aOver.compareTo(bOver);
        if (primary == 0) {
          primary = a.expectedReturnDate.compareTo(b.expectedReturnDate);
        }
      case BagSortOption.highestCost:
        primary = b.cost.compareTo(a.cost);
      case BagSortOption.lowestCost:
        primary = a.cost.compareTo(b.cost);
      case BagSortOption.mostItems:
        primary = b.totalItemCount.compareTo(a.totalItemCount);
      case BagSortOption.pipelineStage:
        primary = a.status.stepIndex.compareTo(b.status.stepIndex);
        if (primary == 0) {
          primary = a.expectedReturnDate.compareTo(b.expectedReturnDate);
        }
    }
    if (primary != 0) return primary;
    return (b.id ?? 0).compareTo(a.id ?? 0);
  }

  /// Groups bags by month (first day of month key), newest month first.
  static Map<DateTime, List<LaundryBag>> groupByMonth(List<LaundryBag> bags) {
    final map = <DateTime, List<LaundryBag>>{};
    for (final bag in bags) {
      final ref = bag.collectedDate ?? bag.dropOffDate;
      final key = DateTime(ref.year, ref.month);
      map.putIfAbsent(key, () => []).add(bag);
    }
    final sortedKeys = map.keys.toList()..sort((a, b) => b.compareTo(a));
    return {for (final k in sortedKeys) k: map[k]!};
  }
}
