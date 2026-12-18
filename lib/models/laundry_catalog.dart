import 'package:flutter/widgets.dart';
import '../core/phosphor_icons.dart';

/// Named garment color preset with a visual swatch.
class LaundryColorPreset {
  const LaundryColorPreset({
    required this.name,
    required this.color,
    this.needsBorder = false,
  });

  final String name;
  final Color color;
  final bool needsBorder;

  /// Curated hostel laundry colors.
  static const List<LaundryColorPreset> presets = [
    LaundryColorPreset(name: 'White', color: Color(0xFFF8FAFC), needsBorder: true),
    LaundryColorPreset(name: 'Black', color: Color(0xFF1E293B)),
    LaundryColorPreset(name: 'Navy', color: Color(0xFF1E3A8A)),
    LaundryColorPreset(name: 'Blue', color: Color(0xFF2563EB)),
    LaundryColorPreset(name: 'Grey', color: Color(0xFF64748B)),
    LaundryColorPreset(name: 'Beige', color: Color(0xFFD6C7AE), needsBorder: true),
    LaundryColorPreset(name: 'Green', color: Color(0xFF15803D)),
    LaundryColorPreset(name: 'Red', color: Color(0xFFDC2626)),
    LaundryColorPreset(name: 'Maroon', color: Color(0xFF7F1D1D)),
    LaundryColorPreset(name: 'Yellow', color: Color(0xFFEAB308)),
    LaundryColorPreset(name: 'Pink', color: Color(0xFFEC4899)),
    LaundryColorPreset(name: 'Brown', color: Color(0xFF78350F)),
    LaundryColorPreset(name: 'Purple', color: Color(0xFF7E22CE)),
    LaundryColorPreset(name: 'Multi', color: Color(0xFF0E7C7B)),
  ];

  /// Looks up a swatch color for a user-supplied color name.
  static Color colorForName(String name) {
    final lower = name.trim().toLowerCase();
    for (final preset in presets) {
      if (preset.name.toLowerCase() == lower) {
        return preset.color;
      }
    }
    if (lower.contains('white') || lower.contains('cream') || lower.contains('ivory')) {
      return const Color(0xFFF8FAFC);
    }
    if (lower.contains('black') || lower.contains('charcoal')) {
      return const Color(0xFF1E293B);
    }
    if (lower.contains('navy')) return const Color(0xFF1E3A8A);
    if (lower.contains('blue') || lower.contains('denim') || lower.contains('sky')) {
      return const Color(0xFF2563EB);
    }
    if (lower.contains('grey') || lower.contains('gray') || lower.contains('silver')) {
      return const Color(0xFF64748B);
    }
    if (lower.contains('green') || lower.contains('olive') || lower.contains('mint')) {
      return const Color(0xFF15803D);
    }
    if (lower.contains('red') || lower.contains('coral')) return const Color(0xFFDC2626);
    if (lower.contains('yellow') || lower.contains('mustard') || lower.contains('gold')) {
      return const Color(0xFFEAB308);
    }
    if (lower.contains('orange') || lower.contains('peach')) return const Color(0xFFEA580C);
    if (lower.contains('pink') || lower.contains('rose')) return const Color(0xFFEC4899);
    if (lower.contains('purple') || lower.contains('violet') || lower.contains('lavender')) {
      return const Color(0xFF7E22CE);
    }
    if (lower.contains('brown') || lower.contains('tan') || lower.contains('khaki')) {
      return const Color(0xFF78350F);
    }
    if (lower.contains('beige')) return const Color(0xFFD6C7AE);
    return const Color(0xFF0E7C7B);
  }

  /// Whether the swatch needs a visible outline on light backgrounds.
  static bool needsOutline(String name) {
    final lower = name.trim().toLowerCase();
    return lower.contains('white') ||
        lower.contains('cream') ||
        lower.contains('ivory') ||
        lower.contains('beige');
  }
}

/// Suggested hostel laundry garment types and their Phosphor icons.
class GarmentTypeCatalog {
  const GarmentTypeCatalog._();

  static const List<String> suggestions = [
    'Shirt',
    'T-Shirt',
    'Jeans',
    'Trousers',
    'Shorts',
    'Hoodie',
    'Kurta',
    'Dress',
    'Bedsheet',
    'Towel',
    'Pillowcase',
    'Socks',
    'Undergarments',
    'Jacket',
    'Handkerchief',
    'Other',
  ];

  /// Returns a fitting Phosphor icon for the given garment type.
  static IconData iconFor(String type) {
    final lower = type.trim().toLowerCase();
    if (lower.contains('t-shirt') || lower.contains('tshirt') || lower.contains('tee')) {
      return PhosphorIconsRegular.tShirt;
    }
    if (lower.contains('shirt') || lower.contains('kurta') || lower.contains('top')) {
      return PhosphorIconsRegular.shirtFolded;
    }
    if (lower.contains('jean') ||
        lower.contains('trouser') ||
        lower.contains('pant') ||
        lower.contains('short') ||
        lower.contains('pyjama') ||
        lower.contains('pajama')) {
      return PhosphorIconsRegular.pants;
    }
    if (lower.contains('hoodie') ||
        lower.contains('jacket') ||
        lower.contains('sweater') ||
        lower.contains('coat')) {
      return PhosphorIconsRegular.hoodie;
    }
    if (lower.contains('dress') || lower.contains('skirt') || lower.contains('saree')) {
      return PhosphorIconsRegular.dress;
    }
    if (lower.contains('bed') || lower.contains('sheet') || lower.contains('pillow') || lower.contains('blanket')) {
      return PhosphorIconsRegular.bed;
    }
    if (lower.contains('towel') || lower.contains('napkin') || lower.contains('kerchief')) {
      return PhosphorIconsRegular.stack;
    }
    if (lower.contains('sock')) return PhosphorIconsRegular.sock;
    if (lower.contains('shoe') || lower.contains('sneaker')) {
      return PhosphorIconsRegular.sneaker;
    }
    if (lower.contains('bag') || lower.contains('backpack')) {
      return PhosphorIconsRegular.backpack;
    }
    return PhosphorIconsRegular.coatHanger;
  }
}
