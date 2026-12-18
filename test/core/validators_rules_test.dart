import 'package:flutter_test/flutter_test.dart';
import 'package:laundrylog/core/validators.dart';

void main() {
  test('validateTitle trims leading and trailing spaces before length check', () {
    expect(LaundryValidators.validateTitle('  A  '), isNotNull);
    expect(LaundryValidators.validateTitle('  AB  '), isNull);
  });

  test('validateCost allows decimal amounts and rejects letters', () {
    expect(LaundryValidators.validateCost('49.99'), isNull);
    expect(LaundryValidators.validateCost('0.00'), isNull);
    expect(LaundryValidators.validateCost('12O'), isNotNull);
  });

  test('validateDateOrder rejects return date one day before drop-off', () {
    expect(
      LaundryValidators.validateDateOrder(
        DateTime(2026, 12, 18),
        DateTime(2026, 12, 17),
      ),
      isNotNull,
    );
  });
}
