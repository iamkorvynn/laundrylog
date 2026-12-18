import 'package:flutter_test/flutter_test.dart';
import 'package:laundrylog/data/database_helper.dart';
import 'package:laundrylog/data/laundry_repository.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

import '../helpers/test_fakes.dart';

void main() {
  setUpAll(() => sqfliteFfiInit());

  test('SqliteLaundryRepository returns empty settings map defaults on fresh DB',
      () async {
    final helper = DatabaseHelper(
      factory: databaseFactoryFfi,
      customPath: inMemoryDatabasePath,
    );
    final repo = SqliteLaundryRepository(helper);
    try {
      final settings = await repo.loadSettings();
      expect(settings.onboardingCompleted, isFalse);
      expect(settings.defaultTurnaroundDays, 2);
      expect(settings.notificationsEnabled, isTrue);
    } finally {
      await repo.close();
    }
  });
}
