import 'package:flutter_test/flutter_test.dart';
import 'package:laundrylog/data/database_helper.dart';
import 'package:laundrylog/data/laundry_repository.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

import '../helpers/test_fakes.dart';

void main() {
  setUpAll(() => sqfliteFfiInit());

  test('SqliteLaundryRepository preserves item notes across updateBag', () async {
    final helper = DatabaseHelper(
      factory: databaseFactoryFfi,
      customPath: inMemoryDatabasePath,
    );
    final repo = SqliteLaundryRepository(helper);
    try {
      final created = await repo.insertBag(
        makeBag(
          items: [makeItem(itemType: 'Shirt', count: 2, notes: 'Starch lightly')],
        ),
      );
      final updated = await repo.updateBag(created.copyWith(cost: 160));
      expect(updated.items.single.notes, 'Starch lightly');
    } finally {
      await repo.close();
    }
  });
}
