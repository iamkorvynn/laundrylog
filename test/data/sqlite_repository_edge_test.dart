import 'package:flutter_test/flutter_test.dart';
import 'package:laundrylog/data/database_helper.dart';
import 'package:laundrylog/data/laundry_repository.dart';
import 'package:laundrylog/models/laundry_status.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

import '../helpers/test_fakes.dart';

void main() {
  setUpAll(() {
    sqfliteFfiInit();
  });

  late DatabaseHelper helper;
  late SqliteLaundryRepository repo;

  setUp(() {
    helper = DatabaseHelper(
      factory: databaseFactoryFfi,
      customPath: inMemoryDatabasePath,
    );
    repo = SqliteLaundryRepository(helper);
  });

  tearDown(() async {
    await repo.close();
  });

  group('SqliteLaundryRepository advanced scenarios', () {
    test('stores and retrieves Unicode titles, vendors, and notes intact',
        () async {
      final created = await repo.insertBag(
        makeBag(
          bagCode: 'UNI-01',
          title: 'Hostel Kurta & Dupatta — Block C',
          vendorName: 'Sharma Dhobi™',
          notes: 'Extra starch on collar • handle carefully',
          items: [
            makeItem(itemType: 'Kurta', count: 2, color: 'Ivory', notes: '₹20'),
          ],
        ),
      );
      final loaded = await repo.loadBagById(created.id!);
      expect(loaded?.title, 'Hostel Kurta & Dupatta — Block C');
      expect(loaded?.vendorName, 'Sharma Dhobi™');
      expect(loaded?.notes, 'Extra starch on collar • handle carefully');
      expect(loaded?.items.single.notes, '₹20');
    });

    test('persists zero cost, empty items, and null vendor/notes cleanly',
        () async {
      final created = await repo.insertBag(
        makeBag(
          bagCode: 'MIN-01',
          vendorName: null,
          cost: 0,
          notes: null,
          reminderEnabled: false,
          items: const [],
        ).copyWith(clearReminderTime: true),
      );
      final loaded = await repo.loadBagById(created.id!);
      expect(loaded?.vendorName, isNull);
      expect(loaded?.cost, 0.0);
      expect(loaded?.notes, isNull);
      expect(loaded?.reminderEnabled, isFalse);
      expect(loaded?.reminderTime, isNull);
      expect(loaded?.items, isEmpty);
    });

    test('preserves fractional currency cost accurately', () async {
      final created = await repo.insertBag(makeBag(cost: 123.75));
      final loaded = await repo.loadBagById(created.id!);
      expect(loaded?.cost, closeTo(123.75, 0.0001));
    });

    test('maintains separate item and history lists across multiple bags',
        () async {
      final a = await repo.insertBag(
        makeBag(
          bagCode: 'A1',
          items: [makeItem(itemType: 'Shirt', count: 2)],
        ),
      );
      final b = await repo.insertBag(
        makeBag(
          bagCode: 'B1',
          items: [
            makeItem(itemType: 'Jeans', count: 1),
            makeItem(itemType: 'Towel', count: 3),
          ],
        ),
      );
      await repo.updateStatus(
        b.id!,
        LaundryStatus.washing,
        changedAt: DateTime(2026, 12, 18, 11),
      );
      final loadedA = await repo.loadBagById(a.id!);
      final loadedB = await repo.loadBagById(b.id!);
      expect(loadedA?.items.length, 1);
      expect(loadedA?.history.length, 1);
      expect(loadedB?.items.length, 2);
      expect(loadedB?.history.length, 2);
    });

    test('deleteBag on one bag does not affect sibling bags', () async {
      final a = await repo.insertBag(makeBag(bagCode: 'KEEP'));
      final b = await repo.insertBag(makeBag(bagCode: 'DROP'));
      await repo.deleteBag(b.id!);
      expect(await repo.loadBagById(a.id!), isNotNull);
      expect(await repo.loadBagById(b.id!), isNull);
    });

    test('updateBag with empty items removes all previous items for that bag',
        () async {
      final created = await repo.insertBag(
        makeBag(
          items: [
            makeItem(itemType: 'Shirt', count: 2),
            makeItem(itemType: 'Shorts', count: 1),
          ],
        ),
      );
      final updated = await repo.updateBag(created.copyWith(items: const []));
      expect(updated.items, isEmpty);
      final reloaded = await repo.loadBagById(created.id!);
      expect(reloaded?.items, isEmpty);
    });

    test('handles 25 inserted bags with deterministic DESC ordering', () async {
      for (var i = 1; i <= 25; i++) {
        await repo.insertBag(
          makeBag(
            bagCode: 'BAG-${i.toString().padLeft(3, '0')}',
            dropOffDate: DateTime(2026, 11, i),
          ),
        );
      }
      final all = await repo.loadAllBags();
      expect(all.length, 25);
      expect(all.first.bagCode, 'BAG-025');
      expect(all.last.bagCode, 'BAG-001');
    });

    test('setSetting overwrites existing setting value', () async {
      await repo.setSetting('default_vendor', 'Block A');
      await repo.setSetting('default_vendor', 'Block D');
      final settings = await repo.loadSettings();
      expect(settings.defaultVendor, 'Block D');
    });

    test('closing DatabaseHelper twice is safe', () async {
      await helper.database;
      await helper.close();
      await expectLater(helper.close(), completes);
    });
  });
}
