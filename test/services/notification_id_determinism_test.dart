import 'package:flutter_test/flutter_test.dart';
import 'package:laundrylog/services/notification_service.dart';

import '../helpers/test_fakes.dart';

void main() {
  test('LocalNotificationService notificationIdForBag is deterministic', () {
    expect(
      LocalNotificationService.notificationIdForBag(17),
      LocalNotificationService.notificationIdForBag(17),
    );
    expect(
      LocalNotificationService.notificationIdForBag(17),
      isNot(LocalNotificationService.notificationIdForBag(18)),
    );
  });

  test('LocalNotificationService skips scheduling when bag reminder disabled',
      () async {
    final service = LocalNotificationService();
    await expectLater(
      service.scheduleForBag(
        makeBag(id: 9, reminderEnabled: false),
        globalEnabled: true,
        now: kTestNow,
      ),
      completes,
    );
  });
}
