import 'package:flutter_test/flutter_test.dart';
import 'package:laundrylog/core/formatters.dart';

void main() {
  test('currency formats large values with thousands separators', () {
    expect(LaundryFormatters.currency(12345, '₹'), '₹12,345');
    expect(LaundryFormatters.currency(1234.5, '\$'), '\$1,234.50');
  });

  test('suggestBagCode starts at BAG-001 when empty', () {
    expect(LaundryFormatters.suggestBagCode(0), 'BAG-001');
  });

  test('suggestBagCode zero-pads numbers under 100 and keeps 100+ intact', () {
    expect(LaundryFormatters.suggestBagCode(8), 'BAG-009');
    expect(LaundryFormatters.suggestBagCode(99), 'BAG-100');
  });
}
