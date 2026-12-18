import 'package:flutter_test/flutter_test.dart';
import 'package:laundrylog/models/laundry_catalog.dart';

void main() {
  test('LaundryColorPreset contains expected hostel staples', () {
    final names = LaundryColorPreset.presets.map((p) => p.name).toSet();
    expect(names, containsAll(['White', 'Black', 'Navy', 'Blue', 'Grey', 'Multi']));
  });

  test('colorForName maps charcoal to black and coral to red', () {
    expect(
      LaundryColorPreset.colorForName('Charcoal'),
      LaundryColorPreset.colorForName('Black'),
    );
    expect(
      LaundryColorPreset.colorForName('Coral'),
      LaundryColorPreset.colorForName('Red'),
    );
  });

  test('colorForName falls back to Multi teal for unrecognized names', () {
    expect(
      LaundryColorPreset.colorForName('Holographic'),
      LaundryColorPreset.colorForName('Multi'),
    );
  });
}
