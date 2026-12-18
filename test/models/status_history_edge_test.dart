import 'package:flutter_test/flutter_test.dart';
import 'package:laundrylog/models/laundry_status.dart';
import 'package:laundrylog/models/status_history_entry.dart';

void main() {
  group('StatusHistoryEntry edge cases', () {
    final ts = DateTime(2026, 12, 18, 14, 25);

    test('toMap omits id when null', () {
      final entry = StatusHistoryEntry(
        bagId: 4,
        fromStatus: null,
        toStatus: LaundryStatus.queued,
        changedAt: ts,
      );
      final map = entry.toMap();
      expect(map.containsKey('id'), isFalse);
      expect(map['from_status'], isNull);
      expect(map['to_status'], 'queued');
      expect(map['bag_id'], 4);
    });

    test('toMap includes id when present', () {
      final entry = StatusHistoryEntry(
        id: 19,
        bagId: 4,
        fromStatus: LaundryStatus.ready,
        toStatus: LaundryStatus.collected,
        changedAt: ts,
      );
      final map = entry.toMap();
      expect(map['id'], 19);
      expect(map['from_status'], 'ready');
      expect(map['to_status'], 'collected');
    });

    test('fromMap handles invalid changed_at string gracefully', () {
      final entry = StatusHistoryEntry.fromMap(const {
        'bag_id': 2,
        'to_status': 'washing',
        'changed_at': 'not-a-date',
      });
      expect(entry.bagId, 2);
      expect(entry.toStatus, LaundryStatus.washing);
      expect(entry.changedAt, isA<DateTime>());
    });

    test('fromMap treats null from_status as creation record', () {
      final entry = StatusHistoryEntry.fromMap({
        'bag_id': 8,
        'from_status': null,
        'to_status': 'queued',
        'changed_at': ts.toIso8601String(),
      });
      expect(entry.fromStatus, isNull);
      expect(entry.description, 'Created as Queued');
    });

    test('equality differentiates timestamps and transitions', () {
      final a = StatusHistoryEntry(
        id: 1,
        bagId: 1,
        fromStatus: LaundryStatus.queued,
        toStatus: LaundryStatus.washing,
        changedAt: ts,
      );
      final b = StatusHistoryEntry(
        id: 1,
        bagId: 1,
        fromStatus: LaundryStatus.queued,
        toStatus: LaundryStatus.ready,
        changedAt: ts,
      );
      final c = StatusHistoryEntry(
        id: 1,
        bagId: 1,
        fromStatus: LaundryStatus.queued,
        toStatus: LaundryStatus.washing,
        changedAt: ts.add(const Duration(minutes: 1)),
      );
      expect(a == b, isFalse);
      expect(a == c, isFalse);
    });

    test('description supports reverse transitions too', () {
      final entry = StatusHistoryEntry(
        bagId: 5,
        fromStatus: LaundryStatus.collected,
        toStatus: LaundryStatus.ready,
        changedAt: ts,
      );
      expect(entry.description, 'Collected → Ready');
    });
  });
}
