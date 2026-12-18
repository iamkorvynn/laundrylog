import 'laundry_status.dart';

/// Audit record for a status pipeline transition on a laundry bag.
class StatusHistoryEntry {
  const StatusHistoryEntry({
    this.id,
    required this.bagId,
    this.fromStatus,
    required this.toStatus,
    required this.changedAt,
  });

  final int? id;
  final int bagId;
  final LaundryStatus? fromStatus;
  final LaundryStatus toStatus;
  final DateTime changedAt;

  /// Human-readable description of the transition.
  String get description {
    if (fromStatus == null) {
      return 'Created as ${toStatus.label}';
    }
    return '${fromStatus!.label} → ${toStatus.label}';
  }

  Map<String, Object?> toMap() {
    final map = <String, Object?>{
      'bag_id': bagId,
      'from_status': fromStatus?.storageKey,
      'to_status': toStatus.storageKey,
      'changed_at': changedAt.toIso8601String(),
    };
    if (id != null) map['id'] = id;
    return map;
  }

  factory StatusHistoryEntry.fromMap(Map<String, Object?> map) {
    final fromRaw = map['from_status'] as String?;
    return StatusHistoryEntry(
      id: map['id'] as int?,
      bagId: (map['bag_id'] as num).toInt(),
      fromStatus: fromRaw == null || fromRaw.isEmpty
          ? null
          : LaundryStatus.fromStorageKey(fromRaw),
      toStatus: LaundryStatus.fromStorageKey(map['to_status'] as String?),
      changedAt: DateTime.tryParse(map['changed_at'] as String? ?? '') ??
          DateTime.now(),
    );
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is StatusHistoryEntry &&
        other.id == id &&
        other.bagId == bagId &&
        other.fromStatus == fromStatus &&
        other.toStatus == toStatus &&
        other.changedAt == changedAt;
  }

  @override
  int get hashCode => Object.hash(id, bagId, fromStatus, toStatus, changedAt);
}
