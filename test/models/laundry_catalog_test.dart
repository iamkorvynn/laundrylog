import 'package:flutter_test/flutter_test.dart';
import 'package:laundrylog/core/phosphor_icons.dart';
import 'package:laundrylog/models/laundry_catalog.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  group('LaundryColorPreset', () {
    test('contains curated preset list with unique names', () {
      final names =
          LaundryColorPreset.presets.map((p) => p.name.toLowerCase()).toSet();
      expect(names.length, LaundryColorPreset.presets.length);
      expect(LaundryColorPreset.presets.length, greaterThanOrEqualTo(12));
    });

    test('colorForName resolves exact presets case-insensitively', () {
      for (final preset in LaundryColorPreset.presets) {
        expect(
          LaundryColorPreset.colorForName(preset.name.toLowerCase()),
          preset.color,
        );
        expect(
          LaundryColorPreset.colorForName(' ${preset.name.toUpperCase()} '),
          preset.color,
        );
      }
    });

    test('colorForName handles fuzzy colour descriptions', () {
      expect(
        LaundryColorPreset.colorForName('Cream white'),
        const Color(0xFFF8FAFC),
      );
      expect(
        LaundryColorPreset.colorForName('Charcoal'),
        const Color(0xFF1E293B),
      );
      expect(
        LaundryColorPreset.colorForName('Light denim blue'),
        const Color(0xFF2563EB),
      );
      expect(
        LaundryColorPreset.colorForName('Olive green'),
        const Color(0xFF15803D),
      );
      expect(
        LaundryColorPreset.colorForName('Mustard'),
        const Color(0xFFEAB308),
      );
      expect(
        LaundryColorPreset.colorForName('Lavender'),
        const Color(0xFF7E22CE),
      );
      expect(
        LaundryColorPreset.colorForName('Khaki'),
        const Color(0xFF78350F),
      );
      expect(
        LaundryColorPreset.colorForName('Peach'),
        const Color(0xFFEA580C),
      );
    });

    test('colorForName handles navy, gray, red, pink, beige, and fallback', () {
      expect(
        LaundryColorPreset.colorForName('Deep Navy'),
        const Color(0xFF1E3A8A),
      );
      expect(
        LaundryColorPreset.colorForName('Ash Gray'),
        const Color(0xFF64748B),
      );
      expect(
        LaundryColorPreset.colorForName('Coral Red'),
        const Color(0xFFDC2626),
      );
      expect(
        LaundryColorPreset.colorForName('Rose'),
        const Color(0xFFEC4899),
      );
      expect(
        LaundryColorPreset.colorForName('Sand Beige'),
        const Color(0xFFD6C7AE),
      );
      expect(
        LaundryColorPreset.colorForName('Mystery'),
        const Color(0xFF0E7C7B),
      );
    });

    test('needsOutline identifies light colours accurately', () {
      expect(LaundryColorPreset.needsOutline('White'), isTrue);
      expect(LaundryColorPreset.needsOutline('Cream'), isTrue);
      expect(LaundryColorPreset.needsOutline('Ivory'), isTrue);
      expect(LaundryColorPreset.needsOutline('Beige'), isTrue);
      expect(LaundryColorPreset.needsOutline('Black'), isFalse);
      expect(LaundryColorPreset.needsOutline('Navy'), isFalse);
      expect(LaundryColorPreset.needsOutline('Red'), isFalse);
    });
  });

  group('GarmentTypeCatalog', () {
    test('suggestions list is non-empty and unique', () {
      final set = GarmentTypeCatalog.suggestions.toSet();
      expect(set.length, GarmentTypeCatalog.suggestions.length);
      expect(set.contains('Shirt'), isTrue);
      expect(set.contains('T-Shirt'), isTrue);
      expect(set.contains('Jeans'), isTrue);
      expect(set.contains('Bedsheet'), isTrue);
      expect(set.contains('Towel'), isTrue);
    });

    test('iconFor maps common garment types to Phosphor icons', () {
      expect(
        GarmentTypeCatalog.iconFor('T-Shirt'),
        PhosphorIconsRegular.tShirt,
      );
      expect(
        GarmentTypeCatalog.iconFor('Cotton Tee'),
        PhosphorIconsRegular.tShirt,
      );
      expect(
        GarmentTypeCatalog.iconFor('Formal Shirt'),
        PhosphorIconsRegular.shirtFolded,
      );
      expect(
        GarmentTypeCatalog.iconFor('Kurta'),
        PhosphorIconsRegular.shirtFolded,
      );
      expect(GarmentTypeCatalog.iconFor('Jeans'), PhosphorIconsRegular.pants);
      expect(
        GarmentTypeCatalog.iconFor('Trousers'),
        PhosphorIconsRegular.pants,
      );
      expect(GarmentTypeCatalog.iconFor('Shorts'), PhosphorIconsRegular.pants);
      expect(
        GarmentTypeCatalog.iconFor('Hoodie'),
        PhosphorIconsRegular.hoodie,
      );
      expect(
        GarmentTypeCatalog.iconFor('Winter Jacket'),
        PhosphorIconsRegular.hoodie,
      );
      expect(GarmentTypeCatalog.iconFor('Dress'), PhosphorIconsRegular.dress);
      expect(GarmentTypeCatalog.iconFor('Bedsheet'), PhosphorIconsRegular.bed);
      expect(
        GarmentTypeCatalog.iconFor('Pillowcase'),
        PhosphorIconsRegular.bed,
      );
      expect(GarmentTypeCatalog.iconFor('Towel'), PhosphorIconsRegular.stack);
      expect(GarmentTypeCatalog.iconFor('Socks'), PhosphorIconsRegular.sock);
      expect(
        GarmentTypeCatalog.iconFor('Sneakers'),
        PhosphorIconsRegular.sneaker,
      );
      expect(
        GarmentTypeCatalog.iconFor('Backpack'),
        PhosphorIconsRegular.backpack,
      );
      expect(
        GarmentTypeCatalog.iconFor('Custom Item'),
        PhosphorIconsRegular.coatHanger,
      );
    });

    test('every garment icon uses PhosphorRegular font', () {
      for (final type in GarmentTypeCatalog.suggestions) {
        expect(GarmentTypeCatalog.iconFor(type).fontFamily, 'PhosphorRegular');
      }
    });
  });
}
