import 'package:flutter_test/flutter_test.dart';
import 'package:laundrylog/core/validators.dart';

void main() {
  test('validateBagCode rejects disallowed punctuation symbols', () {
    for (final bad in ['BAG@1', 'BAG\$2', 'BAG%3', 'BAG*4', 'BAG?5']) {
      expect(LaundryValidators.validateBagCode(bad), isNotNull);
    }
  });

  test('validateItemType and validateItemColor reject whitespace-only strings', () {
    expect(LaundryValidators.validateItemType('   '), isNotNull);
    expect(LaundryValidators.validateItemColor('   '), isNotNull);
  });
}
