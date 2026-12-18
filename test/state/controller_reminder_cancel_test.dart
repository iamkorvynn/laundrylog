import 'package:flutter_test/flutter_test.dart';
import 'package:laundrylog/models/laundry_status.dart';
import 'package:laundrylog/state/app_controller.dart';

import '../helpers/test_fakes.dart';

void main() {
  test('AppController cancels reminder when updating bag to collected',
      () async {
    final reminders = RecordingReminderService();
    final controller = AppController(
      repository: InMemoryLaundryRepository(),
      reminders: reminders,
      clock: () => kTestNow,
    );
    await controller.initialize();
    final created = await controller.addBag(makeBag(status: LaundryStatus.queued));
    await controller.updateBag(
      created.copyWith(status: LaundryStatus.collected),
    );
    expect(reminders.canceledBagIds, contains(created.id!));
  });
}
