import 'package:flutter_test/flutter_test.dart';
import 'package:laundrylog/data/database_helper.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

void main() {
  setUpAll(() {
    sqfliteFfiInit();
  });

  late DatabaseHelper helper;

  setUp(() {
    helper = DatabaseHelper(
      factory: databaseFactoryFfi,
      customPath: inMemoryDatabasePath,
    );
  });

  tearDown(() async {
    await helper.close();
  });

  group('SQLite schema inspection', () {
    test('creates all four expected tables', () async {
      final db = await helper.database;
      final rows = await db.rawQuery(
        "SELECT name FROM sqlite_master WHERE type = 'table'",
      );
      final tables = rows.map((r) => r['name'] as String).toSet();
      expect(tables, contains(DatabaseHelper.bagsTable));
      expect(tables, contains(DatabaseHelper.bagItemsTable));
      expect(tables, contains(DatabaseHelper.statusHistoryTable));
      expect(tables, contains(DatabaseHelper.settingsTable));
    });

    test('bags table contains every required column', () async {
      final db = await helper.database;
      final info = await db.rawQuery('PRAGMA table_info(${DatabaseHelper.bagsTable})');
      final cols = info.map((r) => r['name'] as String).toSet();
      for (final col in [
        'id',
        'bag_code',
        'title',
        'vendor_name',
        'drop_off_date',
        'expected_return_date',
        'collected_date',
        'status',
        'cost',
        'notes',
        'reminder_enabled',
        'reminder_time',
        'created_at',
        'updated_at',
      ]) {
        expect(cols, contains(col));
      }
    });

    test('bag_items table contains foreign key to bags with ON DELETE CASCADE',
        () async {
      final db = await helper.database;
      final fks = await db.rawQuery(
        'PRAGMA foreign_key_list(${DatabaseHelper.bagItemsTable})',
      );
      expect(fks.single['table'], DatabaseHelper.bagsTable);
      expect(fks.single['on_delete'], 'CASCADE');
    });

    test('status_history table contains foreign key to bags with ON DELETE CASCADE',
        () async {
      final db = await helper.database;
      final fks = await db.rawQuery(
        'PRAGMA foreign_key_list(${DatabaseHelper.statusHistoryTable})',
      );
      expect(fks.single['table'], DatabaseHelper.bagsTable);
      expect(fks.single['on_delete'], 'CASCADE');
    });

    test('app_settings table has key primary key and value column', () async {
      final db = await helper.database;
      final info = await db.rawQuery(
        'PRAGMA table_info(${DatabaseHelper.settingsTable})',
      );
      final byName = {for (final r in info) r['name'] as String: r};
      expect(byName['key']?['pk'], 1);
      expect(byName.containsKey('value'), isTrue);
    });

    test('database version matches DatabaseHelper.databaseVersion', () async {
      final db = await helper.database;
      final ver = await db.getVersion();
      expect(ver, DatabaseHelper.databaseVersion);
    });
  });
}
