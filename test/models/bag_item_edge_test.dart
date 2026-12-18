import 'package:flutter_test/flutter_test.dart';
import 'package:laundrylog/models/bag_item.dart';

void main() {
  group('BagItem edge cases', () {
    test('copyWith clears id, bagId, and notes independently', () {
      const item = BagItem(
        id: 10,
        bagId: 5,
        itemType: 'Kurta',
        count: 2,
        color: 'White',
        notes: 'Gentle cycle',
      );
      final cleared = item.copyWith(
        clearId: true,
        clearBagId: true,
        clearNotes: true,
      );
      expect(cleared.id, isNull);
      expect(cleared.bagId, isNull);
      expect(cleared.notes, isNull);
      expect(cleared.itemType, 'Kurta');
      expect(cleared.count, 2);
      expect(cleared.color, 'White');
    });

    test('toMap trims whitespace and converts empty notes to null', () {
      const item = BagItem(
        itemType: '  T-Shirt  ',
        count: 3,
        color: '  Navy  ',
        notes: '   ',
      );
      final map = item.toMap();
      expect(map['item_type'], 'T-Shirt');
      expect(map['color'], 'Navy');
      expect(map['notes'], isNull);
      expect(map.containsKey('id'), isFalse);
      expect(map.containsKey('bag_id'), isFalse);
    });

    test('toMap overrideBagId takes precedence over instance bagId', () {
      const item = BagItem(
        id: 1,
        bagId: 9,
        itemType: 'Jeans',
        count: 1,
        color: 'Blue',
      );
      expect(item.toMap(overrideBagId: 42)['bag_id'], 42);
    });

    test('fromMap applies sensible defaults for missing optional fields', () {
      final restored = BagItem.fromMap(const {});
      expect(restored.id, isNull);
      expect(restored.bagId, isNull);
      expect(restored.itemType, '');
      expect(restored.count, 1);
      expect(restored.color, 'Multi');
      expect(restored.notes, isNull);
    });

    test('fromMap converts num double count to int', () {
      final restored = BagItem.fromMap(const {
        'item_type': 'Socks',
        'count': 4.0,
        'color': 'Black',
      });
      expect(restored.count, 4);
    });

    test('summary preserves Unicode garment names and colors', () {
      const item = BagItem(itemType: 'Kurti', count: 1, color: 'Crimson');
      expect(item.summary, '1 Crimson Kurti');
    });

    test('equality distinguishes differing notes and colors', () {
      const a = BagItem(
        id: 1,
        bagId: 1,
        itemType: 'Shirt',
        count: 2,
        color: 'White',
        notes: 'Iron',
      );
      final b = a.copyWith(notes: 'No iron');
      final c = a.copyWith(color: 'Blue');
      expect(a == b, isFalse);
      expect(a == c, isFalse);
      expect(a == a, isTrue);
    });

    test('toString includes key identifying details', () {
      const item = BagItem(
        id: 7,
        bagId: 3,
        itemType: 'Hoodie',
        count: 1,
        color: 'Grey',
      );
      final text = item.toString();
      expect(text, contains('Hoodie'));
      expect(text, contains('Grey'));
      expect(text, contains('7'));
    });
  });
}
