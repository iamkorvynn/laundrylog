import 'package:flutter_test/flutter_test.dart';
import 'package:laundrylog/core/phosphor_icons.dart';
import 'package:laundrylog/models/laundry_catalog.dart';

void main() {
  test('GarmentTypeCatalog maps hoodie, jacket, sweater, and coat to hoodie icon', () {
    for (final word in ['Hoodie', 'Jacket', 'Sweater', 'Coat']) {
      expect(GarmentTypeCatalog.iconFor(word), PhosphorIconsRegular.hoodie);
    }
  });

  test('GarmentTypeCatalog maps dress, skirt, and saree to dress icon', () {
    for (final word in ['Dress', 'Skirt', 'Saree']) {
      expect(GarmentTypeCatalog.iconFor(word), PhosphorIconsRegular.dress);
    }
  });

  test('GarmentTypeCatalog maps towel, napkin, and handkerchief to stack icon', () {
    for (final word in ['Towel', 'Napkin', 'Handkerchief']) {
      expect(GarmentTypeCatalog.iconFor(word), PhosphorIconsRegular.stack);
    }
  });
}
