import 'package:flutter_test/flutter_test.dart';
import 'package:laundrylog/data/database_helper.dart';
import 'package:laundrylog/data/laundry_repository.dart';
import 'package:laundrylog/models/app_settings.dart';
import 'package:laundrylog/models/laundry_status.dart';
import 'package:material_ui/material_ui.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';
import 'package:sqflite/utils/utils.dart' as sqflite_utils;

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

  group('SqliteLaundryRepository empty-first schema', () {
    test('starts completely empty with no seed bags or items', () async {
      final bags = await repo.loadAllBags();
      expect(bags, isEmpty);
      final db = await helper.database;
      expect(
        sqflite_utils.firstIntValue(await db.rawQuery('SELECT COUNT(*) FROM bags')),
        0,
      );
      expect(
        sqflite_utils.firstIntValue(
          await db.rawQuery('SELECT COUNT(*) FROM bag_items'),
        ),
        0,
      );
      expect(
        sqflite_utils.firstIntValue(
          await db.rawQuery('SELECT COUNT(*) FROM status_history'),
        ),
        0,
      );
    });

    test('returns default AppSettings before anything is saved', () async {
      final settings = await repo.loadSettings();
      expect(settings, const AppSettings());
    });

    test('enables foreign_keys pragma', () async {
      final db = await helper.database;
      final res = await db.rawQuery('PRAGMA foreign_keys');
      expect(res.first['foreign_keys'], 1);
    });

    test('creates indexes for status, drop_off, and foreign keys', () async {
      final db = await helper.database;
      final rows = await db.rawQuery(
        "SELECT name FROM sqlite_master WHERE type = 'index'",
      );
      final names = rows.map((r) => r['name'] as String).toSet();
      expect(names.contains('idx_bags_status'), isTrue);
      expect(names.contains('idx_bags_drop_off'), isTrue);
      expect(names.contains('idx_bag_items_bag_id'), isTrue);
      expect(names.contains('idx_status_history_bag_id'), isTrue);
    });
  });

  group('SqliteLaundryRepository bag CRUD', () {
    test('inserts bag with items and auto-creates initial history entry',
        () async {
      final created = await repo.insertBag(
        makeBag(
          bagCode: 'BAG-101',
          title: 'Monday Laundry',
          items: [
            makeItem(itemType: 'Shirt', count: 3, color: 'White'),
            makeItem(itemType: 'Jeans', count: 1, color: 'Blue'),
          ],
        ),
      );

      expect(created.id, isNotNull);
      expect(created.bagCode, 'BAG-101');
      expect(created.items.length, 2);
      expect(created.totalItemCount, 4);
      expect(created.history.length, 1);
      expect(created.history.single.fromStatus, isNull);
      expect(created.history.single.toStatus, LaundryStatus.queued);
    });

    test('loads all bags ordered by drop_off_date DESC', () async {
      await repo.insertBag(
        makeBag(bagCode: 'OLD', dropOffDate: DateTime(2026, 12, 1)),
      );
      await repo.insertBag(
        makeBag(bagCode: 'NEW', dropOffDate: DateTime(2026, 12, 15)),
      );
      await repo.insertBag(
        makeBag(bagCode: 'MID', dropOffDate: DateTime(2026, 12, 8)),
      );

      final all = await repo.loadAllBags();
      expect(all.map((b) => b.bagCode), ['NEW', 'MID', 'OLD']);
    });

    test('loadBagById returns null for unknown id', () async {
      expect(await repo.loadBagById(9999), isNull);
    });

    test('updates bag metadata and replaces items transactionally', () async {
      final created = await repo.insertBag(
        makeBag(
          bagCode: 'BAG-010',
          title: 'Initial',
          cost: 100,
          items: [makeItem(itemType: 'Shirt', count: 2)],
        ),
      );
      final updated = await repo.updateBag(
        created.copyWith(
          title: 'Updated Title',
          cost: 175.5,
          vendorName: 'Campus Express',
          items: [
            makeItem(itemType: 'Hoodie', count: 1, color: 'Black'),
            makeItem(itemType: 'Towel', count: 2, color: 'Green'),
          ],
        ),
      );

      expect(updated.title, 'Updated Title');
      expect(updated.cost, 175.5);
      expect(updated.vendorName, 'Campus Express');
      expect(updated.items.length, 2);
      expect(updated.items.map((i) => i.itemType), ['Hoodie', 'Towel']);
      expect(updated.history.length, 1); // status unchanged
    });

    test('updateBag logs status history when status changes', () async {
      final created = await repo.insertBag(makeBag(status: LaundryStatus.queued));
      final updated = await repo.updateBag(
        created.copyWith(
          status: LaundryStatus.ready,
          updatedAt: DateTime(2026, 12, 18, 12, 0),
        ),
      );
      expect(updated.history.length, 2);
      expect(updated.history.last.fromStatus, LaundryStatus.queued);
      expect(updated.history.last.toStatus, LaundryStatus.ready);
    });

    test('updateBag throws on missing id or non-existent row', () async {
      expect(
        () => repo.updateBag(makeBag()),
        throwsA(isA<ArgumentError>()),
      );
      expect(
        () => repo.updateBag(makeBag(id: 404)),
        throwsA(isA<StateError>()),
      );
    });

    test('updateStatus sets collected_date on collected and clears on revert',
        () async {
      final created = await repo.insertBag(makeBag(status: LaundryStatus.queued));
      final t1 = DateTime(2026, 12, 18, 11, 0);
      final t2 = DateTime(2026, 12, 18, 15, 0);

      final collected = await repo.updateStatus(
        created.id!,
        LaundryStatus.collected,
        changedAt: t1,
      );
      expect(collected.status, LaundryStatus.collected);
      expect(collected.collectedDate, t1);
      expect(collected.history.length, 2);

      final reverted = await repo.updateStatus(
        created.id!,
        LaundryStatus.ready,
        changedAt: t2,
      );
      expect(reverted.status, LaundryStatus.ready);
      expect(reverted.collectedDate, isNull);
      expect(reverted.history.length, 3);
    });

    test('updateStatus is a no-op when status is unchanged', () async {
      final created = await repo.insertBag(makeBag(status: LaundryStatus.washing));
      final same = await repo.updateStatus(
        created.id!,
        LaundryStatus.washing,
        changedAt: DateTime(2026, 12, 18, 14, 0),
      );
      expect(same.history.length, 1);
    });

    test('updateStatus throws for missing bag', () async {
      expect(
        () => repo.updateStatus(
          777,
          LaundryStatus.ready,
          changedAt: kTestNow,
        ),
        throwsA(isA<StateError>()),
      );
    });

    test('deleteBag cascades removal of items and status_history', () async {
      final created = await repo.insertBag(
        makeBag(
          items: [
            makeItem(itemType: 'Shirt', count: 2),
            makeItem(itemType: 'Socks', count: 3),
          ],
        ),
      );
      await repo.updateStatus(
        created.id!,
        LaundryStatus.washing,
        changedAt: kTestNow,
      );
      await repo.deleteBag(created.id!);

      final db = await helper.database;
      expect(await repo.loadBagById(created.id!), isNull);
      expect(
        sqflite_utils.firstIntValue(
          await db.rawQuery('SELECT COUNT(*) FROM bag_items'),
        ),
        0,
      );
      expect(
        sqflite_utils.firstIntValue(
          await db.rawQuery('SELECT COUNT(*) FROM status_history'),
        ),
        0,
      );
    });

    test('restoreBag brings back bag, id, items, and full history', () async {
      final created = await repo.insertBag(
        makeBag(
          bagCode: 'UNDO-1',
          items: [makeItem(itemType: 'Kurta', count: 2, color: 'White')],
        ),
      );
      final moved = await repo.updateStatus(
        created.id!,
        LaundryStatus.washing,
        changedAt: kTestNow,
      );
      await repo.deleteBag(moved.id!);
      final restored = await repo.restoreBag(moved);

      expect(restored.id, moved.id);
      expect(restored.bagCode, 'UNDO-1');
      expect(restored.items.length, 1);
      expect(restored.items.single.itemType, 'Kurta');
      expect(restored.history.length, 2);
    });

    test('clearAllBags removes all bags, items, and history while keeping settings',
        () async {
      await repo.saveSettings(const AppSettings(themeMode: ThemeMode.dark));
      await repo.insertBag(makeBag(bagCode: 'A'));
      await repo.insertBag(makeBag(bagCode: 'B'));

      await repo.clearAllBags();
      expect(await repo.loadAllBags(), isEmpty);
      final settings = await repo.loadSettings();
      expect(settings.themeMode, ThemeMode.dark);
    });
  });

  group('SqliteLaundryRepository settings persistence', () {
    test('saves and reloads full AppSettings', () async {
      const target = AppSettings(
        themeMode: ThemeMode.dark,
        accentKey: 'terracotta_tag',
        onboardingCompleted: true,
        currencySymbol: '€',
        defaultTurnaroundDays: 3,
        defaultVendor: 'Block C',
        notificationsEnabled: false,
        reminderHour: 17,
        reminderMinute: 15,
      );
      await repo.saveSettings(target);
      expect(await repo.loadSettings(), target);
    });

    test('setSetting updates a single key without clobbering others', () async {
      await repo.saveSettings(
        const AppSettings(
          themeMode: ThemeMode.light,
          accentKey: 'fresh_sage',
          currencySymbol: '\$',
        ),
      );
      await repo.setSetting('theme_mode', 'dark');
      final loaded = await repo.loadSettings();
      expect(loaded.themeMode, ThemeMode.dark);
      expect(loaded.accentKey, 'fresh_sage');
      expect(loaded.currencySymbol, '\$');
    });
  });
}
