import 'package:flutter_test/flutter_test.dart';
import 'package:laundrylog/models/bag_item.dart';

void main() {
  group('BagItem', () {
    test('summary formats count, colour, and type', () {
      const item = BagItem(itemType: 'T-Shirt', count: 3, color: 'Navy');
      expect(item.summary, '3 Navy T-Shirt');
    });

    test('toMap omits null id and bagId', () {
      const item = BagItem(itemType: 'Shirt', count: 2, color: 'White');
      final map = item.toMap();
      expect(map.containsKey('id'), isFalse);
      expect(map.containsKey('bag_id'), isFalse);
      expect(map['item_type'], 'Shirt');
      expect(map['count'], 2);
      expect(map['color'], 'White');
      expect(map['notes'], isNull);
    });

    test('toMap trims whitespace and clears empty notes', () {
      const item = BagItem(
        id: 7,
        bagId: 3,
        itemType: '  Jeans  ',
        count: 1,
        color: '  Blue ',
        notes: '   ',
      );
      final map = item.toMap();
      expect(map['id'], 7);
      expect(map['bag_id'], 3);
      expect(map['item_type'], 'Jeans');
      expect(map['color'], 'Blue');
      expect(map['notes'], isNull);
    });

    test('toMap overrideBagId takes precedence', () {
      const item = BagItem(
        bagId: 1,
        itemType: 'Towel',
        count: 1,
        color: 'Green',
      );
      final map = item.toMap(overrideBagId: 42);
      expect(map['bag_id'], 42);
    });

    test('fromMap restores all fields', () {
      final item = BagItem.fromMap({
        'id': 11,
        'bag_id': 4,
        'item_type': 'Kurta',
        'count': 3,
        'color': 'White',
        'notes': 'Gentle wash',
      });
      expect(item.id, 11);
      expect(item.bagId, 4);
      expect(item.itemType, 'Kurta');
      expect(item.count, 3);
      expect(item.color, 'White');
      expect(item.notes, 'Gentle wash');
    });

    test('fromMap provides defaults for missing optional fields', () {
      final item = BagItem.fromMap({'item_type': 'Socks'});
      expect(item.id, isNull);
      expect(item.bagId, isNull);
      expect(item.count, 1);
      expect(item.color, 'Multi');
      expect(item.notes, isNull);
    });

    test('round-trips cleanly through toMap/fromMap', () {
      const original = BagItem(
        id: 9,
        bagId: 2,
        itemType: 'Hoodie',
        count: 2,
        color: 'Black',
        notes: 'Inside out',
      );
      final restored = BagItem.fromMap(original.toMap());
      expect(restored, original);
      expect(restored.hashCode, original.hashCode);
    });

    test('copyWith clears nullable fields when requested', () {
      const original = BagItem(
        id: 5,
        bagId: 2,
        itemType: 'Shirt',
        count: 1,
        color: 'White',
        notes: 'Stain',
      );
      final cleared = original.copyWith(
        clearId: true,
        clearBagId: true,
        clearNotes: true,
      );
      expect(cleared.id, isNull);
      expect(cleared.bagId, isNull);
      expect(cleared.notes, isNull);
      expect(cleared.itemType, 'Shirt');
    });

    test('toString contains key fields', () {
      const item = BagItem(
        id: 1,
        bagId: 2,
        itemType: 'Bedsheet',
        count: 1,
        color: 'Beige',
      );
      expect(item.toString(), contains('Bedsheet'));
      expect(item.toString(), contains('Beige'));
    });

    test('equality distinguishes different counts', () {
      const a = BagItem(itemType: 'Shirt', count: 1, color: 'White');
      const b = BagItem(itemType: 'Shirt', count: 2, color: 'White');
      expect(a == b, isFalse);
    });
  });
}
