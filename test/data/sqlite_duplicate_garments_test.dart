import 'package:flutter_test/flutter_test.dart';
import 'package:laundrylog/data/database_helper.dart';
import 'package:laundrylog/data/laundry_repository.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

import '../helpers/test_fakes.dart';

void main() {
  setUpAll(() => sqfliteFfiInit());

  test('SqliteLaundryRepository stores multiple items with identical garment types',
      () async {
    final helper = DatabaseHelper(
      factory: databaseFactoryFfi,
      customPath: inMemoryDatabasePath,
    );
    final repo = SqliteLaundryRepository(helper);
    try {
      final created = await repo.insertBag(
        makeBag(
          items: [
            makeItem(itemType: 'Shirt', count: 2, color: 'White'),
            makeItem(itemType: 'Shirt', count: 3, color: 'Black'),
          ],
        ),
      );
      final loaded = await repo.loadBagById(created.id!);
      expect(loaded?.items.length, 2);
      expect(loaded?.totalItemCount, 5);
    } finally {
      await repo.close();
    }
  });
}
