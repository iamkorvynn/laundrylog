import 'package:flutter_test/flutter_test.dart';
import 'package:laundrylog/core/phosphor_icons.dart';
import 'package:laundrylog/models/laundry_status.dart';

void main() {
  group('LaundryStatus', () {
    test('has exactly four pipeline stages in order', () {
      expect(LaundryStatus.values, [
        LaundryStatus.queued,
        LaundryStatus.washing,
        LaundryStatus.ready,
        LaundryStatus.collected,
      ]);
    });

    test('labels are human readable', () {
      expect(LaundryStatus.queued.label, 'Queued');
      expect(LaundryStatus.washing.label, 'Washing');
      expect(LaundryStatus.ready.label, 'Ready');
      expect(LaundryStatus.collected.label, 'Collected');
    });

    test('descriptions are non-empty', () {
      for (final s in LaundryStatus.values) {
        expect(s.description.isNotEmpty, isTrue);
      }
    });

    test('storageKey matches enum name', () {
      expect(LaundryStatus.queued.storageKey, 'queued');
      expect(LaundryStatus.washing.storageKey, 'washing');
      expect(LaundryStatus.ready.storageKey, 'ready');
      expect(LaundryStatus.collected.storageKey, 'collected');
    });

    test('stepIndex runs from 0 to 3', () {
      expect(LaundryStatus.queued.stepIndex, 0);
      expect(LaundryStatus.washing.stepIndex, 1);
      expect(LaundryStatus.ready.stepIndex, 2);
      expect(LaundryStatus.collected.stepIndex, 3);
    });

    test('progress fractions increase monotonically', () {
      expect(LaundryStatus.queued.progress, 0.25);
      expect(LaundryStatus.washing.progress, 0.50);
      expect(LaundryStatus.ready.progress, 0.75);
      expect(LaundryStatus.collected.progress, 1.00);
    });

    test('isActive is false only for collected', () {
      expect(LaundryStatus.queued.isActive, isTrue);
      expect(LaundryStatus.washing.isActive, isTrue);
      expect(LaundryStatus.ready.isActive, isTrue);
      expect(LaundryStatus.collected.isActive, isFalse);
    });

    test('next transitions sequentially and stops at collected', () {
      expect(LaundryStatus.queued.next, LaundryStatus.washing);
      expect(LaundryStatus.washing.next, LaundryStatus.ready);
      expect(LaundryStatus.ready.next, LaundryStatus.collected);
      expect(LaundryStatus.collected.next, isNull);
    });

    test('previous transitions backward and stops at queued', () {
      expect(LaundryStatus.queued.previous, isNull);
      expect(LaundryStatus.washing.previous, LaundryStatus.queued);
      expect(LaundryStatus.ready.previous, LaundryStatus.washing);
      expect(LaundryStatus.collected.previous, LaundryStatus.ready);
    });

    test('nextActionLabel matches pipeline transitions', () {
      expect(LaundryStatus.queued.nextActionLabel, 'Start Washing');
      expect(LaundryStatus.washing.nextActionLabel, 'Mark Ready');
      expect(LaundryStatus.ready.nextActionLabel, 'Mark Collected');
      expect(LaundryStatus.collected.nextActionLabel, 'Collected');
    });

    test('uses Phosphor regular icon font', () {
      for (final s in LaundryStatus.values) {
        expect(s.icon.fontFamily, 'PhosphorRegular');
        expect(s.filledIcon.fontFamily, 'PhosphorFill');
      }
      expect(LaundryStatus.washing.icon, PhosphorIconsRegular.washingMachine);
      expect(LaundryStatus.ready.filledIcon, PhosphorIconsFill.checkCircle);
    });

    test('fromStorageKey parses valid values case-insensitively', () {
      expect(LaundryStatus.fromStorageKey('queued'), LaundryStatus.queued);
      expect(LaundryStatus.fromStorageKey('WASHING'), LaundryStatus.washing);
      expect(LaundryStatus.fromStorageKey(' Ready '), LaundryStatus.ready);
      expect(
        LaundryStatus.fromStorageKey('Collected'),
        LaundryStatus.collected,
      );
    });

    test('fromStorageKey falls back to queued for null or unknown', () {
      expect(LaundryStatus.fromStorageKey(null), LaundryStatus.queued);
      expect(LaundryStatus.fromStorageKey(''), LaundryStatus.queued);
      expect(LaundryStatus.fromStorageKey('ironing'), LaundryStatus.queued);
    });
  });
}
