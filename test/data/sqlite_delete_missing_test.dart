import 'package:flutter_test/flutter_test.dart';
import 'package:laundrylog/data/database_helper.dart';
import 'package:laundrylog/data/laundry_repository.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

import '../helpers/test_fakes.dart';

void main() {
  setUpAll(() => sqfliteFfiInit());

  test('SqliteLaundryRepository handles repeated deleteBag on missing id safely',
      () async {
    final helper = DatabaseHelper(
      factory: databaseFactoryFfi,
      customPath: inMemoryDatabasePath,
    );
    final repo = SqliteLaundryRepository(helper);
    try {
      final b = await repo.insertBag(makeBag());
      await repo.deleteBag(b.id!);
      await expectLater(repo.deleteBag(b.id!), completes);
      await expectLater(repo.deleteBag(99999), completes);
    } finally {
      await repo.close();
    }
  });
}
