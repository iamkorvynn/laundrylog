/// A single garment entry inside a laundry bag (e.g., 3x White T-Shirt).
class BagItem {
  const BagItem({
    this.id,
    this.bagId,
    required this.itemType,
    required this.count,
    required this.color,
    this.notes,
  });

  final int? id;
  final int? bagId;
  final String itemType;
  final int count;
  final String color;
  final String? notes;

  /// Creates a copy with optional field overrides.
  BagItem copyWith({
    int? id,
    bool clearId = false,
    int? bagId,
    bool clearBagId = false,
    String? itemType,
    int? count,
    String? color,
    String? notes,
    bool clearNotes = false,
  }) {
    return BagItem(
      id: clearId ? null : (id ?? this.id),
      bagId: clearBagId ? null : (bagId ?? this.bagId),
      itemType: itemType ?? this.itemType,
      count: count ?? this.count,
      color: color ?? this.color,
      notes: clearNotes ? null : (notes ?? this.notes),
    );
  }

  /// Short display summary like "3 White T-Shirt".
  String get summary => '$count $color $itemType';

  /// Converts to a SQLite row map.
  Map<String, Object?> toMap({int? overrideBagId}) {
    final map = <String, Object?>{
      'item_type': itemType.trim(),
      'count': count,
      'color': color.trim(),
      'notes': _cleanNullable(notes),
    };
    if (id != null) map['id'] = id;
    final resolvedBagId = overrideBagId ?? bagId;
    if (resolvedBagId != null) map['bag_id'] = resolvedBagId;
    return map;
  }

  /// Restores from a SQLite row map.
  factory BagItem.fromMap(Map<String, Object?> map) {
    return BagItem(
      id: map['id'] as int?,
      bagId: map['bag_id'] as int?,
      itemType: (map['item_type'] as String? ?? '').trim(),
      count: (map['count'] as num?)?.toInt() ?? 1,
      color: (map['color'] as String? ?? 'Multi').trim(),
      notes: _cleanNullable(map['notes'] as String?),
    );
  }

  static String? _cleanNullable(String? value) {
    if (value == null) return null;
    final trimmed = value.trim();
    return trimmed.isEmpty ? null : trimmed;
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is BagItem &&
        other.id == id &&
        other.bagId == bagId &&
        other.itemType == itemType &&
        other.count == count &&
        other.color == color &&
        other.notes == notes;
  }

  @override
  int get hashCode => Object.hash(id, bagId, itemType, count, color, notes);

  @override
  String toString() =>
      'BagItem(id: $id, bagId: $bagId, itemType: $itemType, count: $count, color: $color)';
}
