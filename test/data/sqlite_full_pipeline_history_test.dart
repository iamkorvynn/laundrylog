import 'package:flutter_test/flutter_test.dart';
import 'package:laundrylog/data/database_helper.dart';
import 'package:laundrylog/data/laundry_repository.dart';
import 'package:laundrylog/models/laundry_status.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

import '../helpers/test_fakes.dart';

void main() {
  setUpAll(() => sqfliteFfiInit());

  test('SqliteLaundryRepository records chronological full 4-stage pipeline history',
      () async {
    final helper = DatabaseHelper(
      factory: databaseFactoryFfi,
      customPath: inMemoryDatabasePath,
    );
    final repo = SqliteLaundryRepository(helper);
    try {
      final b = await repo.insertBag(makeBag(status: LaundryStatus.queued));
      await repo.updateStatus(b.id!, LaundryStatus.washing, changedAt: DateTime(2026, 12, 18, 10));
      await repo.updateStatus(b.id!, LaundryStatus.ready, changedAt: DateTime(2026, 12, 18, 14));
      final done = await repo.updateStatus(b.id!, LaundryStatus.collected, changedAt: DateTime(2026, 12, 18, 18));
      expect(done.history.length, 4);
      expect(done.history.map((h) => h.toStatus), LaundryStatus.values);
    } finally {
      await repo.close();
    }
  });
}
