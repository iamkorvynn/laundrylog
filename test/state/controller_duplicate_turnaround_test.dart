import 'package:flutter_test/flutter_test.dart';
import 'package:laundrylog/models/laundry_status.dart';
import 'package:laundrylog/state/app_controller.dart';

import '../helpers/test_fakes.dart';

void main() {
  test('AppController duplicateBag uses current defaultVendor and turnaround',
      () async {
    final controller = AppController(
      repository: InMemoryLaundryRepository(),
      reminders: RecordingReminderService(),
      clock: () => kTestNow,
    );
    await controller.initialize();
    await controller.setDefaultTurnaroundDays(4);

    final src = await controller.addBag(
      makeBag(bagCode: 'BAG-001', status: LaundryStatus.collected),
    );
    final dup = await controller.duplicateBag(src);
    expect(dup.expectedReturnDate, DateTime(2026, 12, 22));
    expect(dup.status, LaundryStatus.queued);
  });
}
