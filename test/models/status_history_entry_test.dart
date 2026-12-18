import 'package:flutter_test/flutter_test.dart';
import 'package:laundrylog/models/laundry_status.dart';
import 'package:laundrylog/models/status_history_entry.dart';

void main() {
  group('StatusHistoryEntry', () {
    final ts = DateTime(2026, 12, 18, 9, 15);

    test('description formats creation record', () {
      final entry = StatusHistoryEntry(
        bagId: 1,
        fromStatus: null,
        toStatus: LaundryStatus.queued,
        changedAt: ts,
      );
      expect(entry.description, 'Created as Queued');
    });

    test('description formats transition arrow', () {
      final entry = StatusHistoryEntry(
        bagId: 1,
        fromStatus: LaundryStatus.washing,
        toStatus: LaundryStatus.ready,
        changedAt: ts,
      );
      expect(entry.description, 'Washing → Ready');
    });

    test('toMap and fromMap round-trip cleanly', () {
      final entry = StatusHistoryEntry(
        id: 4,
        bagId: 2,
        fromStatus: LaundryStatus.queued,
        toStatus: LaundryStatus.washing,
        changedAt: ts,
      );
      final restored = StatusHistoryEntry.fromMap(entry.toMap());
      expect(restored, entry);
      expect(restored.hashCode, entry.hashCode);
    });

    test('fromMap treats empty from_status as null', () {
      final restored = StatusHistoryEntry.fromMap({
        'bag_id': 3,
        'from_status': '',
        'to_status': 'ready',
        'changed_at': ts.toIso8601String(),
      });
      expect(restored.fromStatus, isNull);
      expect(restored.toStatus, LaundryStatus.ready);
    });

    test('fromMap falls back to queued for unknown to_status', () {
      final restored = StatusHistoryEntry.fromMap({
        'bag_id': 3,
        'from_status': 'unknown',
        'to_status': 'unknown',
        'changed_at': ts.toIso8601String(),
      });
      expect(restored.fromStatus, LaundryStatus.queued);
      expect(restored.toStatus, LaundryStatus.queued);
    });
  });
}
