import 'package:flutter_test/flutter_test.dart';
import 'package:laundrylog/core/phosphor_icons.dart';
import 'package:laundrylog/models/laundry_catalog.dart';

void main() {
  group('LaundryColorPreset fuzzy matching edge cases', () {
    test('resolves cream and ivory synonyms to white swatch', () {
      final white = LaundryColorPreset.colorForName('White');
      expect(LaundryColorPreset.colorForName('Cream'), white);
      expect(LaundryColorPreset.colorForName('Ivory'), white);
    });

    test('resolves denim and sky synonyms to blue swatch', () {
      final blue = LaundryColorPreset.colorForName('Blue');
      expect(LaundryColorPreset.colorForName('Light Denim'), blue);
      expect(LaundryColorPreset.colorForName('Sky Blue'), blue);
    });

    test('resolves olive and mint synonyms to green swatch', () {
      final green = LaundryColorPreset.colorForName('Green');
      expect(LaundryColorPreset.colorForName('Olive'), green);
      expect(LaundryColorPreset.colorForName('Mint'), green);
    });

    test('resolves mustard and gold to yellow swatch', () {
      final yellow = LaundryColorPreset.colorForName('Yellow');
      expect(LaundryColorPreset.colorForName('Mustard'), yellow);
      expect(LaundryColorPreset.colorForName('Gold'), yellow);
    });

    test('resolves violet and lavender to purple swatch', () {
      final purple = LaundryColorPreset.colorForName('Purple');
      expect(LaundryColorPreset.colorForName('Violet'), purple);
      expect(LaundryColorPreset.colorForName('Lavender'), purple);
    });

    test('resolves tan and khaki to brown swatch', () {
      final brown = LaundryColorPreset.colorForName('Brown');
      expect(LaundryColorPreset.colorForName('Tan'), brown);
      expect(LaundryColorPreset.colorForName('Khaki'), brown);
    });

    test('needsOutline is false for dark shades', () {
      expect(LaundryColorPreset.needsOutline('Black'), isFalse);
      expect(LaundryColorPreset.needsOutline('Navy'), isFalse);
      expect(LaundryColorPreset.needsOutline('Maroon'), isFalse);
    });

    test('needsOutline is true for light shades case-insensitively', () {
      expect(LaundryColorPreset.needsOutline('OFF WHITE'), isTrue);
      expect(LaundryColorPreset.needsOutline('cream'), isTrue);
      expect(LaundryColorPreset.needsOutline('IVORY'), isTrue);
      expect(LaundryColorPreset.needsOutline('warm beige'), isTrue);
    });
  });

  group('GarmentTypeCatalog icon mapping edge cases', () {
    test('maps tee and tshirt variants to tShirt icon', () {
      expect(GarmentTypeCatalog.iconFor('Tee'), PhosphorIconsRegular.tShirt);
      expect(
        GarmentTypeCatalog.iconFor('tshirt'),
        PhosphorIconsRegular.tShirt,
      );
    });

    test('maps trousers, shorts, and pajamas to pants icon', () {
      expect(
        GarmentTypeCatalog.iconFor('Trousers'),
        PhosphorIconsRegular.pants,
      );
      expect(
        GarmentTypeCatalog.iconFor('Gym Shorts'),
        PhosphorIconsRegular.pants,
      );
      expect(
        GarmentTypeCatalog.iconFor('Pyjama'),
        PhosphorIconsRegular.pants,
      );
    });

    test('maps blanket and pillowcase to bed icon', () {
      expect(
        GarmentTypeCatalog.iconFor('Blanket'),
        PhosphorIconsRegular.bed,
      );
      expect(
        GarmentTypeCatalog.iconFor('Pillowcase'),
        PhosphorIconsRegular.bed,
      );
    });

    test('maps sneakers and backpacks accurately', () {
      expect(
        GarmentTypeCatalog.iconFor('Sneaker'),
        PhosphorIconsRegular.sneaker,
      );
      expect(
        GarmentTypeCatalog.iconFor('Backpack'),
        PhosphorIconsRegular.backpack,
      );
    });

    test('falls back to coatHanger for unknown garment type', () {
      expect(
        GarmentTypeCatalog.iconFor('Mystery Cloth'),
        PhosphorIconsRegular.coatHanger,
      );
    });
  });
}
