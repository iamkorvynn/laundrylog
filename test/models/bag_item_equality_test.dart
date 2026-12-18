import 'package:flutter_test/flutter_test.dart';
import 'package:laundrylog/models/bag_item.dart';

void main() {
  test('BagItem with same values produces identical hashCode', () {
    const a = BagItem(id: 3, bagId: 1, itemType: 'Towel', count: 2, color: 'Blue');
    const b = BagItem(id: 3, bagId: 1, itemType: 'Towel', count: 2, color: 'Blue');
    expect(a, b);
    expect(a.hashCode, b.hashCode);
  });

  test('BagItem toMap retains non-empty trimmed note', () {
    const item = BagItem(itemType: 'Shirt', count: 1, color: 'White', notes: '  Bleach safe ');
    expect(item.toMap()['notes'], 'Bleach safe');
  });

  test('BagItem fromMap preserves explicit bag_id and id', () {
    final item = BagItem.fromMap(const {
      'id': 11,
      'bag_id': 22,
      'item_type': 'Shorts',
      'count': 3,
      'color': 'Grey',
      'notes': 'Quick dry',
    });
    expect(item.id, 11);
    expect(item.bagId, 22);
    expect(item.notes, 'Quick dry');
  });
}
