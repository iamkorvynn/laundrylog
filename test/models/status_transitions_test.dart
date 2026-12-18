import 'package:flutter_test/flutter_test.dart';
import 'package:laundrylog/models/laundry_status.dart';

void main() {
  test('queued has no previous stage and advances to washing', () {
    expect(LaundryStatus.queued.previous, isNull);
    expect(LaundryStatus.queued.next, LaundryStatus.washing);
    expect(LaundryStatus.queued.isActive, isTrue);
  });

  test('collected has no next stage and steps back to ready', () {
    expect(LaundryStatus.collected.next, isNull);
    expect(LaundryStatus.collected.previous, LaundryStatus.ready);
    expect(LaundryStatus.collected.isActive, isFalse);
  });

  test('fromStorageKey rejects numeric and punctuation strings', () {
    expect(LaundryStatus.fromStorageKey('0'), LaundryStatus.queued);
    expect(LaundryStatus.fromStorageKey('ready!'), LaundryStatus.queued);
  });
}
