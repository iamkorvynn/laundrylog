import 'package:flutter_test/flutter_test.dart';
import 'package:laundrylog/models/laundry_status.dart';

void main() {
  group('LaundryStatus pipeline invariants', () {
    test('walking next from queued visits every status exactly once', () {
      final visited = <LaundryStatus>[];
      LaundryStatus? cur = LaundryStatus.queued;
      while (cur != null) {
        visited.add(cur);
        cur = cur.next;
      }
      expect(visited, LaundryStatus.values);
    });

    test('walking previous from collected visits every status in reverse', () {
      final visited = <LaundryStatus>[];
      LaundryStatus? cur = LaundryStatus.collected;
      while (cur != null) {
        visited.add(cur);
        cur = cur.previous;
      }
      expect(visited, LaundryStatus.values.reversed.toList());
    });

    test('stepIndex matches enum index for all statuses', () {
      for (var i = 0; i < LaundryStatus.values.length; i++) {
        expect(LaundryStatus.values[i].stepIndex, i);
      }
    });

    test('progress values stay strictly within (0, 1]', () {
      for (final s in LaundryStatus.values) {
        expect(s.progress, greaterThan(0.0));
        expect(s.progress, lessThanOrEqualTo(1.0));
      }
    });

    test('every status has unique icon and filledIcon codePoints', () {
      final reg = {for (final s in LaundryStatus.values) s.icon.codePoint};
      final fill = {for (final s in LaundryStatus.values) s.filledIcon.codePoint};
      expect(reg.length, LaundryStatus.values.length);
      expect(fill.length, LaundryStatus.values.length);
    });

    test('round-trips every storageKey through fromStorageKey', () {
      for (final s in LaundryStatus.values) {
        expect(LaundryStatus.fromStorageKey(s.storageKey), s);
      }
    });

    test('fromStorageKey trims tabs and newlines around valid keys', () {
      expect(
        LaundryStatus.fromStorageKey('\n\tready\t '),
        LaundryStatus.ready,
      );
      expect(
        LaundryStatus.fromStorageKey('  COLLECTED\n'),
        LaundryStatus.collected,
      );
    });

    test('active statuses are exactly queued, washing, and ready', () {
      final active = LaundryStatus.values.where((s) => s.isActive).toList();
      expect(active, [
        LaundryStatus.queued,
        LaundryStatus.washing,
        LaundryStatus.ready,
      ]);
    });

    test('labels and nextActionLabels are all non-empty', () {
      for (final s in LaundryStatus.values) {
        expect(s.label.trim(), isNotEmpty);
        expect(s.nextActionLabel.trim(), isNotEmpty);
        expect(s.description.trim(), isNotEmpty);
      }
    });
  });
}
