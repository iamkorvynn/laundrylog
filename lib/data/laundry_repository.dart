import 'package:sqflite/sqflite.dart';
import '../models/app_settings.dart';
import '../models/bag_item.dart';
import '../models/laundry_bag.dart';
import '../models/laundry_status.dart';
import '../models/status_history_entry.dart';
import 'database_helper.dart';

/// Persistence contract for LaundryLog bags, items, history, and settings.
abstract interface class LaundryRepository {
  Future<List<LaundryBag>> loadAllBags();
  Future<LaundryBag?> loadBagById(int id);
  Future<LaundryBag> insertBag(LaundryBag bag);
  Future<LaundryBag> updateBag(LaundryBag bag);
  Future<LaundryBag> updateStatus(
    int bagId,
    LaundryStatus newStatus, {
    required DateTime changedAt,
  });
  Future<void> deleteBag(int id);
  Future<LaundryBag> restoreBag(LaundryBag snapshot);
  Future<void> clearAllBags();
  Future<AppSettings> loadSettings();
  Future<void> saveSettings(AppSettings settings);
  Future<void> setSetting(String key, String value);
  Future<void> close();
}

/// Real SQLite-backed implementation of [LaundryRepository].
class SqliteLaundryRepository implements LaundryRepository {
  SqliteLaundryRepository(this._helper);

  final DatabaseHelper _helper;

  @override
  Future<List<LaundryBag>> loadAllBags() async {
    final db = await _helper.database;
    final bagRows = await db.query(
      DatabaseHelper.bagsTable,
      orderBy: 'drop_off_date DESC, id DESC',
    );
    if (bagRows.isEmpty) return [];

    final itemRows = await db.query(
      DatabaseHelper.bagItemsTable,
      orderBy: 'id ASC',
    );
    final historyRows = await db.query(
      DatabaseHelper.statusHistoryTable,
      orderBy: 'changed_at ASC, id ASC',
    );

    final itemsByBag = <int, List<BagItem>>{};
    for (final row in itemRows) {
      final item = BagItem.fromMap(row);
      final bagId = item.bagId;
      if (bagId != null) {
        itemsByBag.putIfAbsent(bagId, () => []).add(item);
      }
    }

    final historyByBag = <int, List<StatusHistoryEntry>>{};
    for (final row in historyRows) {
      final entry = StatusHistoryEntry.fromMap(row);
      historyByBag.putIfAbsent(entry.bagId, () => []).add(entry);
    }

    return bagRows.map((row) {
      final id = (row['id'] as num).toInt();
      return LaundryBag.fromMap(
        row,
        items: itemsByBag[id] ?? const [],
        history: historyByBag[id] ?? const [],
      );
    }).toList();
  }

  @override
  Future<LaundryBag?> loadBagById(int id) async {
    final db = await _helper.database;
    final rows = await db.query(
      DatabaseHelper.bagsTable,
      where: 'id = ?',
      whereArgs: [id],
      limit: 1,
    );
    if (rows.isEmpty) return null;

    final itemRows = await db.query(
      DatabaseHelper.bagItemsTable,
      where: 'bag_id = ?',
      whereArgs: [id],
      orderBy: 'id ASC',
    );
    final historyRows = await db.query(
      DatabaseHelper.statusHistoryTable,
      where: 'bag_id = ?',
      whereArgs: [id],
      orderBy: 'changed_at ASC, id ASC',
    );

    return LaundryBag.fromMap(
      rows.first,
      items: itemRows.map(BagItem.fromMap).toList(),
      history: historyRows.map(StatusHistoryEntry.fromMap).toList(),
    );
  }

  @override
  Future<LaundryBag> insertBag(LaundryBag bag) async {
    final db = await _helper.database;
    final insertedId = await db.transaction<int>((txn) async {
      final bagMap = bag.toMap()..remove('id');
      final id = await txn.insert(DatabaseHelper.bagsTable, bagMap);

      for (final item in bag.items) {
        final itemMap = item.toMap(overrideBagId: id)..remove('id');
        await txn.insert(DatabaseHelper.bagItemsTable, itemMap);
      }

      if (bag.history.isNotEmpty) {
        for (final entry in bag.history) {
          final map = entry.toMap()
            ..remove('id')
            ..['bag_id'] = id;
          await txn.insert(DatabaseHelper.statusHistoryTable, map);
        }
      } else {
        await txn.insert(
          DatabaseHelper.statusHistoryTable,
          StatusHistoryEntry(
            bagId: id,
            fromStatus: null,
            toStatus: bag.status,
            changedAt: bag.createdAt,
          ).toMap(),
        );
      }
      return id;
    });

    final loaded = await loadBagById(insertedId);
    if (loaded == null) {
      throw StateError('Failed to reload newly inserted bag #$insertedId');
    }
    return loaded;
  }

  @override
  Future<LaundryBag> updateBag(LaundryBag bag) async {
    final bagId = bag.id;
    if (bagId == null) {
      throw ArgumentError('Cannot update a bag without an id');
    }
    final db = await _helper.database;
    await db.transaction((txn) async {
      final existingRows = await txn.query(
        DatabaseHelper.bagsTable,
        columns: ['status'],
        where: 'id = ?',
        whereArgs: [bagId],
        limit: 1,
      );
      if (existingRows.isEmpty) {
        throw StateError('Bag #$bagId does not exist');
      }
      final prevStatus =
          LaundryStatus.fromStorageKey(existingRows.first['status'] as String?);

      final updatedMap = bag.toMap()..remove('id');
      await txn.update(
        DatabaseHelper.bagsTable,
        updatedMap,
        where: 'id = ?',
        whereArgs: [bagId],
      );

      await txn.delete(
        DatabaseHelper.bagItemsTable,
        where: 'bag_id = ?',
        whereArgs: [bagId],
      );
      for (final item in bag.items) {
        final itemMap = item.toMap(overrideBagId: bagId)..remove('id');
        await txn.insert(DatabaseHelper.bagItemsTable, itemMap);
      }

      if (prevStatus != bag.status) {
        await txn.insert(
          DatabaseHelper.statusHistoryTable,
          StatusHistoryEntry(
            bagId: bagId,
            fromStatus: prevStatus,
            toStatus: bag.status,
            changedAt: bag.updatedAt,
          ).toMap(),
        );
      }
    });

    final loaded = await loadBagById(bagId);
    if (loaded == null) {
      throw StateError('Failed to reload updated bag #$bagId');
    }
    return loaded;
  }

  @override
  Future<LaundryBag> updateStatus(
    int bagId,
    LaundryStatus newStatus, {
    required DateTime changedAt,
  }) async {
    final db = await _helper.database;
    await db.transaction((txn) async {
      final rows = await txn.query(
        DatabaseHelper.bagsTable,
        where: 'id = ?',
        whereArgs: [bagId],
        limit: 1,
      );
      if (rows.isEmpty) {
        throw StateError('Bag #$bagId does not exist');
      }
      final prevStatus =
          LaundryStatus.fromStorageKey(rows.first['status'] as String?);
      if (prevStatus == newStatus) return;

      final collectedDate = newStatus == LaundryStatus.collected
          ? changedAt.toIso8601String()
          : null;

      await txn.update(
        DatabaseHelper.bagsTable,
        {
          'status': newStatus.storageKey,
          'collected_date': collectedDate,
          'updated_at': changedAt.toIso8601String(),
        },
        where: 'id = ?',
        whereArgs: [bagId],
      );

      await txn.insert(
        DatabaseHelper.statusHistoryTable,
        StatusHistoryEntry(
          bagId: bagId,
          fromStatus: prevStatus,
          toStatus: newStatus,
          changedAt: changedAt,
        ).toMap(),
      );
    });

    final loaded = await loadBagById(bagId);
    if (loaded == null) {
      throw StateError('Failed to reload bag #$bagId after status change');
    }
    return loaded;
  }

  @override
  Future<void> deleteBag(int id) async {
    final db = await _helper.database;
    await db.delete(
      DatabaseHelper.bagsTable,
      where: 'id = ?',
      whereArgs: [id],
    );
  }

  @override
  Future<LaundryBag> restoreBag(LaundryBag snapshot) async {
    final db = await _helper.database;
    final restoredId = await db.transaction<int>((txn) async {
      final map = snapshot.toMap();
      final id = await txn.insert(
        DatabaseHelper.bagsTable,
        map,
        conflictAlgorithm: ConflictAlgorithm.replace,
      );
      for (final item in snapshot.items) {
        final itemMap = item.toMap(overrideBagId: id)..remove('id');
        await txn.insert(DatabaseHelper.bagItemsTable, itemMap);
      }
      for (final entry in snapshot.history) {
        final hMap = entry.toMap()
          ..remove('id')
          ..['bag_id'] = id;
        await txn.insert(DatabaseHelper.statusHistoryTable, hMap);
      }
      return id;
    });

    final loaded = await loadBagById(restoredId);
    if (loaded == null) {
      throw StateError('Failed to restore bag #$restoredId');
    }
    return loaded;
  }

  @override
  Future<void> clearAllBags() async {
    final db = await _helper.database;
    await db.transaction((txn) async {
      await txn.delete(DatabaseHelper.statusHistoryTable);
      await txn.delete(DatabaseHelper.bagItemsTable);
      await txn.delete(DatabaseHelper.bagsTable);
    });
  }

  @override
  Future<AppSettings> loadSettings() async {
    final db = await _helper.database;
    final rows = await db.query(DatabaseHelper.settingsTable);
    final map = <String, String>{};
    for (final row in rows) {
      final key = row['key'] as String?;
      final value = row['value'] as String?;
      if (key != null && value != null) {
        map[key] = value;
      }
    }
    return AppSettings.fromEntries(map);
  }

  @override
  Future<void> saveSettings(AppSettings settings) async {
    final db = await _helper.database;
    final entries = settings.toEntries();
    await db.transaction((txn) async {
      for (final entry in entries.entries) {
        await txn.insert(
          DatabaseHelper.settingsTable,
          {'key': entry.key, 'value': entry.value},
          conflictAlgorithm: ConflictAlgorithm.replace,
        );
      }
    });
  }

  @override
  Future<void> setSetting(String key, String value) async {
    final db = await _helper.database;
    await db.insert(
      DatabaseHelper.settingsTable,
      {'key': key, 'value': value},
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
  }

  @override
  Future<void> close() => _helper.close();
}
