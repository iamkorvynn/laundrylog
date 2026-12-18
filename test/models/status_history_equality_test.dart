import 'package:flutter_test/flutter_test.dart';
import 'package:laundrylog/models/laundry_status.dart';
import 'package:laundrylog/models/status_history_entry.dart';

void main() {
  final t = DateTime(2026, 12, 18, 12, 0);

  test('history entry distinguishes differing bagId', () {
    final a = StatusHistoryEntry(bagId: 1, fromStatus: null, toStatus: LaundryStatus.queued, changedAt: t);
    final b = StatusHistoryEntry(bagId: 2, fromStatus: null, toStatus: LaundryStatus.queued, changedAt: t);
    expect(a == b, isFalse);
  });

  test('history entry description arrow uses unicode arrow', () {
    final entry = StatusHistoryEntry(
      bagId: 1,
      fromStatus: LaundryStatus.queued,
      toStatus: LaundryStatus.collected,
      changedAt: t,
    );
    expect(entry.description, contains('→'));
    expect(entry.description, 'Queued → Collected');
  });
}
