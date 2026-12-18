import 'package:flutter_test/flutter_test.dart';
import 'package:laundrylog/data/database_helper.dart';
import 'package:laundrylog/data/laundry_repository.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

import '../helpers/test_fakes.dart';

void main() {
  setUpAll(() => sqfliteFfiInit());

  test('SqliteLaundryRepository preserves reminder timestamp to the minute',
      () async {
    final helper = DatabaseHelper(
      factory: databaseFactoryFfi,
      customPath: inMemoryDatabasePath,
    );
    final repo = SqliteLaundryRepository(helper);
    try {
      final reminder = DateTime(2026, 12, 22, 18, 45);
      final inserted = await repo.insertBag(makeBag(reminderTime: reminder));
      final loaded = await repo.loadBagById(inserted.id!);
      expect(loaded?.reminderTime, reminder);
    } finally {
      await repo.close();
    }
  });
}
