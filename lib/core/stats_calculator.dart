import '../models/laundry_bag.dart';
import '../models/laundry_status.dart';

/// A single month bar in the spend chart.
class MonthlySpendPoint {
  const MonthlySpendPoint({
    required this.month,
    required this.totalSpend,
    required this.bagCount,
  });

  final DateTime month;
  final double totalSpend;
  final int bagCount;
}

/// Ranked count for a garment type or color breakdown.
class CategoryCount {
  const CategoryCount({
    required this.label,
    required this.count,
  });

  final String label;
  final int count;
}

/// Computed analytics snapshot for the dashboard & Stats screen.
class LaundryStats {
  const LaundryStats({
    required this.totalBags,
    required this.activeBags,
    required this.queuedCount,
    required this.washingCount,
    required this.readyCount,
    required this.collectedCount,
    required this.overdueCount,
    required this.bagsThisMonth,
    required this.bagsLastMonth,
    required this.spendThisMonth,
    required this.spendLastMonth,
    required this.totalSpend,
    required this.avgTurnaroundDays,
    required this.avgCostPerBag,
    required this.avgCostPerItem,
    required this.totalItems,
    required this.monthlySpendSeries,
    required this.topItemTypes,
    required this.topColors,
  });

  final int totalBags;
  final int activeBags;
  final int queuedCount;
  final int washingCount;
  final int readyCount;
  final int collectedCount;
  final int overdueCount;
  final int bagsThisMonth;
  final int bagsLastMonth;
  final double spendThisMonth;
  final double spendLastMonth;
  final double totalSpend;
  final double? avgTurnaroundDays;
  final double avgCostPerBag;
  final double avgCostPerItem;
  final int totalItems;
  final List<MonthlySpendPoint> monthlySpendSeries;
  final List<CategoryCount> topItemTypes;
  final List<CategoryCount> topColors;

  bool get isEmpty => totalBags == 0;

  /// Count for a specific status stage.
  int countForStatus(LaundryStatus status) {
    switch (status) {
      case LaundryStatus.queued:
        return queuedCount;
      case LaundryStatus.washing:
        return washingCount;
      case LaundryStatus.ready:
        return readyCount;
      case LaundryStatus.collected:
        return collectedCount;
    }
  }

  /// Maximum spend in the 6-month chart series (0 if empty).
  double get maxMonthlySpend {
    var maxVal = 0.0;
    for (final p in monthlySpendSeries) {
      if (p.totalSpend > maxVal) maxVal = p.totalSpend;
    }
    return maxVal;
  }

  /// Delta in bags compared to last month.
  int get bagsMonthDelta => bagsThisMonth - bagsLastMonth;

  /// Delta in spend compared to last month.
  double get spendMonthDelta => spendThisMonth - spendLastMonth;
}

/// Pure analytics calculator over a list of [LaundryBag] records.
abstract final class LaundryStatsCalculator {
  static LaundryStats compute(
    List<LaundryBag> bags, {
    required DateTime now,
    int months = 6,
    int topLimit = 5,
  }) {
    final safeMonths = months.clamp(1, 24);
    final thisMonth = DateTime(now.year, now.month);
    final lastMonth = DateTime(now.year, now.month - 1);

    var queued = 0;
    var washing = 0;
    var ready = 0;
    var collected = 0;
    var overdue = 0;
    var bagsThisMonth = 0;
    var bagsLastMonth = 0;
    var spendThisMonth = 0.0;
    var spendLastMonth = 0.0;
    var totalSpend = 0.0;
    var totalItems = 0;

    double turnaroundSum = 0.0;
    var turnaroundSamples = 0;

    final typeCounts = <String, int>{};
    final colorCounts = <String, int>{};
    final monthTotals = <DateTime, double>{};
    final monthBags = <DateTime, int>{};

    for (var i = safeMonths - 1; i >= 0; i--) {
      final m = DateTime(now.year, now.month - i);
      monthTotals[m] = 0.0;
      monthBags[m] = 0;
    }

    for (final bag in bags) {
      switch (bag.status) {
        case LaundryStatus.queued:
          queued++;
        case LaundryStatus.washing:
          washing++;
        case LaundryStatus.ready:
          ready++;
        case LaundryStatus.collected:
          collected++;
      }

      if (bag.isOverdueAt(now)) {
        overdue++;
      }

      totalSpend += bag.cost;
      totalItems += bag.totalItemCount;

      final dropMonth = DateTime(bag.dropOffDate.year, bag.dropOffDate.month);
      if (dropMonth == thisMonth) {
        bagsThisMonth++;
        spendThisMonth += bag.cost;
      } else if (dropMonth == lastMonth) {
        bagsLastMonth++;
        spendLastMonth += bag.cost;
      }

      if (monthTotals.containsKey(dropMonth)) {
        monthTotals[dropMonth] = monthTotals[dropMonth]! + bag.cost;
        monthBags[dropMonth] = monthBags[dropMonth]! + 1;
      }

      final turnaround = bag.turnaroundDays;
      if (turnaround != null) {
        turnaroundSum += turnaround;
        turnaroundSamples++;
      }

      for (final item in bag.items) {
        final typeKey = item.itemType.trim();
        if (typeKey.isNotEmpty) {
          typeCounts[typeKey] = (typeCounts[typeKey] ?? 0) + item.count;
        }
        final colorKey = item.color.trim();
        if (colorKey.isNotEmpty) {
          colorCounts[colorKey] = (colorCounts[colorKey] ?? 0) + item.count;
        }
      }
    }

    final series = monthTotals.entries
        .map(
          (e) => MonthlySpendPoint(
            month: e.key,
            totalSpend: e.value,
            bagCount: monthBags[e.key] ?? 0,
          ),
        )
        .toList();

    List<CategoryCount> rank(Map<String, int> source) {
      final list = source.entries
          .map((e) => CategoryCount(label: e.key, count: e.value))
          .toList()
        ..sort((a, b) {
          final diff = b.count.compareTo(a.count);
          return diff != 0 ? diff : a.label.compareTo(b.label);
        });
      return list.take(topLimit).toList();
    }

    return LaundryStats(
      totalBags: bags.length,
      activeBags: queued + washing + ready,
      queuedCount: queued,
      washingCount: washing,
      readyCount: ready,
      collectedCount: collected,
      overdueCount: overdue,
      bagsThisMonth: bagsThisMonth,
      bagsLastMonth: bagsLastMonth,
      spendThisMonth: spendThisMonth,
      spendLastMonth: spendLastMonth,
      totalSpend: totalSpend,
      avgTurnaroundDays:
          turnaroundSamples == 0 ? null : turnaroundSum / turnaroundSamples,
      avgCostPerBag: bags.isEmpty ? 0.0 : totalSpend / bags.length,
      avgCostPerItem: totalItems == 0 ? 0.0 : totalSpend / totalItems,
      totalItems: totalItems,
      monthlySpendSeries: series,
      topItemTypes: rank(typeCounts),
      topColors: rank(colorCounts),
    );
  }
}
