import 'package:flutter_test/flutter_test.dart';
import 'package:laundrylog/core/formatters.dart';

void main() {
  test('timeOfDay formats midnight and noon accurately', () {
    expect(LaundryFormatters.timeOfDay(0, 0), '12:00 AM');
    expect(LaundryFormatters.timeOfDay(12, 0), '12:00 PM');
  });

  test('turnaround rounds close-to-whole fractions cleanly', () {
    expect(LaundryFormatters.turnaround(3.01), '3d');
    expect(LaundryFormatters.turnaround(1.4), '1.4d');
  });
}
