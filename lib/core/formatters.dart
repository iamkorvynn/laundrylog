import 'package:intl/intl.dart';
import '../models/laundry_bag.dart';
import '../models/laundry_status.dart';

/// Date, currency, and label formatters used consistently across LaundryLog.
abstract final class LaundryFormatters {
  static final DateFormat _shortDate = DateFormat('d MMM');
  static final DateFormat _fullDate = DateFormat('d MMM y');
  static final DateFormat _monthYear = DateFormat('MMMM y');
  static final DateFormat _shortMonth = DateFormat('MMM');
  static final DateFormat _dateTime = DateFormat('d MMM, h:mm a');
  static final DateFormat _timeOnly = DateFormat('h:mm a');

  static String shortDate(DateTime date) => _shortDate.format(date);

  static String fullDate(DateTime date) => _fullDate.format(date);

  static String monthYear(DateTime date) => _monthYear.format(date);

  static String shortMonth(DateTime date) => _shortMonth.format(date);

  static String dateTime(DateTime date) => _dateTime.format(date);

  static String time(DateTime date) => _timeOnly.format(date);

  static String timeOfDay(int hour, int minute) {
    final fake = DateTime(2026, 1, 1, hour.clamp(0, 23), minute.clamp(0, 59));
    return _timeOnly.format(fake);
  }

  /// Formats currency with clean decimal handling (omits `.00` for whole numbers).
  static String currency(double amount, String symbol, {bool forceDecimals = false}) {
    final safe = amount.isFinite ? amount : 0.0;
    final negative = safe < 0;
    final abs = safe.abs();
    final isWhole = (abs - abs.roundToDouble()).abs() < 0.005;
    final fmt = NumberFormat(
      forceDecimals || !isWhole ? '#,##0.00' : '#,##0',
    );
    return '${negative ? '-' : ''}$symbol${fmt.format(abs)}';
  }

  /// Formats a relative day label like "Today", "Tomorrow", "In 2d", "3d overdue".
  static String relativeDueLabel(LaundryBag bag, DateTime now) {
    if (bag.status == LaundryStatus.collected) {
      if (bag.collectedDate != null) {
        return 'Collected ${shortDate(bag.collectedDate!)}';
      }
      return 'Collected';
    }
    final diff = bag.daysUntilDueAt(now);
    if (diff < 0) {
      final days = diff.abs();
      return days == 1 ? '1 day overdue' : '$days days overdue';
    }
    if (diff == 0) return 'Due today';
    if (diff == 1) return 'Due tomorrow';
    return 'Due in $diff days';
  }

  /// Formats item count cleanly with singular/plural noun.
  static String itemCount(int count) => count == 1 ? '1 item' : '$count items';

  /// Formats bag count cleanly with singular/plural noun.
  static String bagCount(int count) => count == 1 ? '1 bag' : '$count bags';

  /// Formats turnaround days concisely (e.g., "2.0d", "1.5d", "Same day").
  static String turnaround(double? days) {
    if (days == null) return '—';
    if (days < 0.05) return 'Same day';
    final isWhole = (days - days.roundToDouble()).abs() < 0.05;
    return isWhole ? '${days.round()}d' : '${days.toStringAsFixed(1)}d';
  }

  /// Formats a short bag code suggestion based on existing bag count.
  static String suggestBagCode(int existingCount, {Iterable<String> usedCodes = const []}) {
    final used = usedCodes.map((c) => c.trim().toUpperCase()).toSet();
    var seq = existingCount + 1;
    while (true) {
      final candidate = 'BAG-${seq.toString().padLeft(3, '0')}';
      if (!used.contains(candidate)) return candidate;
      seq++;
    }
  }
}
