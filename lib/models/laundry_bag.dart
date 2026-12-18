import 'bag_item.dart';
import 'laundry_status.dart';
import 'status_history_entry.dart';

/// A hostel laundry bag/batch tracked through the wash pipeline.
class LaundryBag {
  const LaundryBag({
    this.id,
    required this.bagCode,
    required this.title,
    this.vendorName,
    required this.dropOffDate,
    required this.expectedReturnDate,
    this.collectedDate,
    required this.status,
    this.cost = 0.0,
    this.notes,
    this.reminderEnabled = true,
    this.reminderTime,
    required this.createdAt,
    required this.updatedAt,
    this.items = const [],
    this.history = const [],
  });

  final int? id;
  final String bagCode;
  final String title;
  final String? vendorName;
  final DateTime dropOffDate;
  final DateTime expectedReturnDate;
  final DateTime? collectedDate;
  final LaundryStatus status;
  final double cost;
  final String? notes;
  final bool reminderEnabled;
  final DateTime? reminderTime;
  final DateTime createdAt;
  final DateTime updatedAt;
  final List<BagItem> items;
  final List<StatusHistoryEntry> history;

  /// Total count of garments across all item rows.
  int get totalItemCount =>
      items.fold<int>(0, (sum, item) => sum + item.count);

  /// Distinct garment color names present in this bag.
  List<String> get distinctColors {
    final seen = <String>{};
    final result = <String>[];
    for (final item in items) {
      final key = item.color.trim().toLowerCase();
      if (key.isNotEmpty && seen.add(key)) {
        result.add(item.color.trim());
      }
    }
    return result;
  }

  /// Whether this bag is overdue relative to [now] (date-only comparison).
  bool isOverdueAt(DateTime now) {
    if (status == LaundryStatus.collected) return false;
    final today = DateTime(now.year, now.month, now.day);
    final due = DateTime(
      expectedReturnDate.year,
      expectedReturnDate.month,
      expectedReturnDate.day,
    );
    return due.isBefore(today);
  }

  /// Whole days past the expected return date (0 if not overdue).
  int overdueDaysAt(DateTime now) {
    if (!isOverdueAt(now)) return 0;
    final today = DateTime(now.year, now.month, now.day);
    final due = DateTime(
      expectedReturnDate.year,
      expectedReturnDate.month,
      expectedReturnDate.day,
    );
    return today.difference(due).inDays;
  }

  /// Whole days until expected return (negative if overdue).
  int daysUntilDueAt(DateTime now) {
    final today = DateTime(now.year, now.month, now.day);
    final due = DateTime(
      expectedReturnDate.year,
      expectedReturnDate.month,
      expectedReturnDate.day,
    );
    return due.difference(today).inDays;
  }

  /// Turnaround days between drop-off and collection, or `null` if not collected.
  double? get turnaroundDays {
    if (collectedDate == null) return null;
    final drop = DateTime(dropOffDate.year, dropOffDate.month, dropOffDate.day);
    final done = DateTime(
      collectedDate!.year,
      collectedDate!.month,
      collectedDate!.day,
    );
    final diff = done.difference(drop).inDays;
    return diff < 0 ? 0.0 : diff.toDouble();
  }

  /// Days elapsed since drop-off as of [now].
  int elapsedDaysAt(DateTime now) {
    final drop = DateTime(dropOffDate.year, dropOffDate.month, dropOffDate.day);
    final end = collectedDate != null
        ? DateTime(collectedDate!.year, collectedDate!.month, collectedDate!.day)
        : DateTime(now.year, now.month, now.day);
    final diff = end.difference(drop).inDays;
    return diff < 0 ? 0 : diff;
  }

  /// Cost per garment, or 0 if no garments or zero cost.
  double get costPerItem =>
      totalItemCount == 0 ? 0.0 : (cost / totalItemCount);

  /// Creates a new draft bag duplicating items and vendor for a repeat wash.
  LaundryBag duplicateAsNew({
    required String newBagCode,
    required DateTime now,
    required int turnaroundDays,
    int reminderHour = 9,
    int reminderMinute = 0,
  }) {
    final drop = DateTime(now.year, now.month, now.day);
    final expected = drop.add(Duration(days: turnaroundDays));
    final reminder = DateTime(
      expected.year,
      expected.month,
      expected.day,
      reminderHour,
      reminderMinute,
    );
    return LaundryBag(
      bagCode: newBagCode,
      title: title,
      vendorName: vendorName,
      dropOffDate: drop,
      expectedReturnDate: expected,
      status: LaundryStatus.queued,
      cost: cost,
      notes: notes,
      reminderEnabled: reminderEnabled,
      reminderTime: reminderEnabled ? reminder : null,
      createdAt: now,
      updatedAt: now,
      items: items
          .map((item) => item.copyWith(clearId: true, clearBagId: true))
          .toList(),
    );
  }

  /// Creates a copy with optional field overrides.
  LaundryBag copyWith({
    int? id,
    bool clearId = false,
    String? bagCode,
    String? title,
    String? vendorName,
    bool clearVendorName = false,
    DateTime? dropOffDate,
    DateTime? expectedReturnDate,
    DateTime? collectedDate,
    bool clearCollectedDate = false,
    LaundryStatus? status,
    double? cost,
    String? notes,
    bool clearNotes = false,
    bool? reminderEnabled,
    DateTime? reminderTime,
    bool clearReminderTime = false,
    DateTime? createdAt,
    DateTime? updatedAt,
    List<BagItem>? items,
    List<StatusHistoryEntry>? history,
  }) {
    return LaundryBag(
      id: clearId ? null : (id ?? this.id),
      bagCode: bagCode ?? this.bagCode,
      title: title ?? this.title,
      vendorName: clearVendorName ? null : (vendorName ?? this.vendorName),
      dropOffDate: dropOffDate ?? this.dropOffDate,
      expectedReturnDate: expectedReturnDate ?? this.expectedReturnDate,
      collectedDate:
          clearCollectedDate ? null : (collectedDate ?? this.collectedDate),
      status: status ?? this.status,
      cost: cost ?? this.cost,
      notes: clearNotes ? null : (notes ?? this.notes),
      reminderEnabled: reminderEnabled ?? this.reminderEnabled,
      reminderTime:
          clearReminderTime ? null : (reminderTime ?? this.reminderTime),
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      items: items ?? this.items,
      history: history ?? this.history,
    );
  }

  /// Converts to a SQLite row map for the `bags` table.
  Map<String, Object?> toMap() {
    final map = <String, Object?>{
      'bag_code': bagCode.trim(),
      'title': title.trim(),
      'vendor_name': _cleanNullable(vendorName),
      'drop_off_date': dropOffDate.toIso8601String(),
      'expected_return_date': expectedReturnDate.toIso8601String(),
      'collected_date': collectedDate?.toIso8601String(),
      'status': status.storageKey,
      'cost': cost,
      'notes': _cleanNullable(notes),
      'reminder_enabled': reminderEnabled ? 1 : 0,
      'reminder_time': reminderTime?.toIso8601String(),
      'created_at': createdAt.toIso8601String(),
      'updated_at': updatedAt.toIso8601String(),
    };
    if (id != null) map['id'] = id;
    return map;
  }

  /// Restores from a SQLite row map with optional joined items and history.
  factory LaundryBag.fromMap(
    Map<String, Object?> map, {
    List<BagItem> items = const [],
    List<StatusHistoryEntry> history = const [],
  }) {
    final createdAt = DateTime.tryParse(map['created_at'] as String? ?? '') ??
        DateTime.now();
    return LaundryBag(
      id: map['id'] as int?,
      bagCode: (map['bag_code'] as String? ?? '').trim(),
      title: (map['title'] as String? ?? '').trim(),
      vendorName: _cleanNullable(map['vendor_name'] as String?),
      dropOffDate: DateTime.tryParse(map['drop_off_date'] as String? ?? '') ??
          createdAt,
      expectedReturnDate:
          DateTime.tryParse(map['expected_return_date'] as String? ?? '') ??
              createdAt,
      collectedDate: map['collected_date'] == null
          ? null
          : DateTime.tryParse(map['collected_date'] as String),
      status: LaundryStatus.fromStorageKey(map['status'] as String?),
      cost: (map['cost'] as num?)?.toDouble() ?? 0.0,
      notes: _cleanNullable(map['notes'] as String?),
      reminderEnabled: ((map['reminder_enabled'] as num?)?.toInt() ?? 0) == 1,
      reminderTime: map['reminder_time'] == null
          ? null
          : DateTime.tryParse(map['reminder_time'] as String),
      createdAt: createdAt,
      updatedAt:
          DateTime.tryParse(map['updated_at'] as String? ?? '') ?? createdAt,
      items: items,
      history: history,
    );
  }

  static String? _cleanNullable(String? value) {
    if (value == null) return null;
    final trimmed = value.trim();
    return trimmed.isEmpty ? null : trimmed;
  }

  @override
  String toString() =>
      'LaundryBag(id: $id, code: $bagCode, title: $title, status: ${status.name}, items: ${items.length})';
}
