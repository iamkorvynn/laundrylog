import 'package:path/path.dart' as p;
import 'package:sqflite/sqflite.dart';

/// SQLite schema and connection manager for LaundryLog.
///
/// The database intentionally starts completely empty with no seed or sample
/// records so first-time users see the clean empty state.
class DatabaseHelper {
  DatabaseHelper({
    DatabaseFactory? factory,
    this._customPath,
  }) : _factory = factory ?? databaseFactory;

  static const String databaseName = 'laundrylog.db';
  static const int databaseVersion = 1;

  static const String bagsTable = 'bags';
  static const String bagItemsTable = 'bag_items';
  static const String statusHistoryTable = 'status_history';
  static const String settingsTable = 'app_settings';

  final DatabaseFactory _factory;
  final String? _customPath;
  Database? _database;

  Future<Database> get database async {
    final existing = _database;
    if (existing != null && existing.isOpen) return existing;
    _database = await _open();
    return _database!;
  }

  Future<Database> _open() async {
    final path = _customPath ?? p.join(await _factory.getDatabasesPath(), databaseName);
    return _factory.openDatabase(
      path,
      options: OpenDatabaseOptions(
        version: databaseVersion,
        onConfigure: (db) async {
          await db.execute('PRAGMA foreign_keys = ON');
        },
        onCreate: _onCreate,
      ),
    );
  }

  static Future<void> _onCreate(Database db, int version) async {
    await db.execute('''
      CREATE TABLE $bagsTable (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        bag_code TEXT NOT NULL,
        title TEXT NOT NULL,
        vendor_name TEXT,
        drop_off_date TEXT NOT NULL,
        expected_return_date TEXT NOT NULL,
        collected_date TEXT,
        status TEXT NOT NULL,
        cost REAL NOT NULL DEFAULT 0.0,
        notes TEXT,
        reminder_enabled INTEGER NOT NULL DEFAULT 1,
        reminder_time TEXT,
        created_at TEXT NOT NULL,
        updated_at TEXT NOT NULL
      )
    ''');

    await db.execute('''
      CREATE TABLE $bagItemsTable (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        bag_id INTEGER NOT NULL,
        item_type TEXT NOT NULL,
        count INTEGER NOT NULL DEFAULT 1,
        color TEXT NOT NULL,
        notes TEXT,
        FOREIGN KEY (bag_id) REFERENCES $bagsTable (id) ON DELETE CASCADE
      )
    ''');

    await db.execute('''
      CREATE TABLE $statusHistoryTable (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        bag_id INTEGER NOT NULL,
        from_status TEXT,
        to_status TEXT NOT NULL,
        changed_at TEXT NOT NULL,
        FOREIGN KEY (bag_id) REFERENCES $bagsTable (id) ON DELETE CASCADE
      )
    ''');

    await db.execute('''
      CREATE TABLE $settingsTable (
        key TEXT PRIMARY KEY,
        value TEXT NOT NULL
      )
    ''');

    await db.execute(
      'CREATE INDEX idx_bags_status ON $bagsTable (status)',
    );
    await db.execute(
      'CREATE INDEX idx_bags_drop_off ON $bagsTable (drop_off_date)',
    );
    await db.execute(
      'CREATE INDEX idx_bag_items_bag_id ON $bagItemsTable (bag_id)',
    );
    await db.execute(
      'CREATE INDEX idx_status_history_bag_id ON $statusHistoryTable (bag_id)',
    );
  }

  Future<void> close() async {
    final db = _database;
    _database = null;
    if (db != null && db.isOpen) {
      await db.close();
    }
  }
}
