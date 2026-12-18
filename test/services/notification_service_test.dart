import 'package:flutter_test/flutter_test.dart';
import 'package:laundrylog/models/laundry_status.dart';
import 'package:laundrylog/services/notification_service.dart';

import '../helpers/test_fakes.dart';

void main() {
  group('LocalNotificationService constants and IDs', () {
    test('uses stable non-empty channel metadata', () {
      expect(LocalNotificationService.channelId, 'laundrylog_reminders');
      expect(LocalNotificationService.channelName, 'Pickup Reminders');
      expect(LocalNotificationService.channelDescription, isNotEmpty);
    });

    test('notificationIdForBag offsets cleanly away from low IDs', () {
      expect(LocalNotificationService.notificationIdForBag(1), 10001);
      expect(LocalNotificationService.notificationIdForBag(42), 10042);
      expect(LocalNotificationService.notificationIdForBag(0), 10000);
    });

    test('notificationIdForBag never collides with testNotificationId', () {
      expect(
        LocalNotificationService.notificationIdForBag(1),
        isNot(LocalNotificationService.testNotificationId),
      );
      expect(
        LocalNotificationService.notificationIdForBag(999),
        isNot(LocalNotificationService.testNotificationId),
      );
    });

    test('notificationIdForBag is strictly monotonic for positive bag ids', () {
      final a = LocalNotificationService.notificationIdForBag(5);
      final b = LocalNotificationService.notificationIdForBag(6);
      expect(b, greaterThan(a));
    });
  });

  group('NoopReminderService contract', () {
    const service = NoopReminderService();

    test('initialize completes without throwing', () async {
      await expectLater(service.initialize(), completes);
    });

    test('requestPermission always resolves true', () async {
      expect(await service.requestPermission(), isTrue);
    });

    test('scheduleForBag completes for active and collected bags', () async {
      await expectLater(
        service.scheduleForBag(makeBag(id: 1), globalEnabled: true, now: kTestNow),
        completes,
      );
      await expectLater(
        service.scheduleForBag(
          makeBag(id: 2, status: LaundryStatus.collected),
          globalEnabled: false,
          now: kTestNow,
        ),
        completes,
      );
    });

    test('cancelForBag completes safely', () async {
      await expectLater(service.cancelForBag(123), completes);
    });

    test('cancelAll completes safely', () async {
      await expectLater(service.cancelAll(), completes);
    });

    test('showTestNotification completes safely', () async {
      await expectLater(service.showTestNotification(), completes);
    });
  });

  group('LocalNotificationService guard rails', () {
    test('scheduleForBag returns immediately when bag id is null', () async {
      final service = LocalNotificationService();
      await expectLater(
        service.scheduleForBag(
          makeBag(id: null),
          globalEnabled: true,
          now: kTestNow,
        ),
        completes,
      );
    });

    test('cancelForBag before initialize is a safe no-op', () async {
      final service = LocalNotificationService();
      await expectLater(service.cancelForBag(7), completes);
    });

    test('cancelAll before initialize is a safe no-op', () async {
      final service = LocalNotificationService();
      await expectLater(service.cancelAll(), completes);
    });

    test('scheduleForBag with globalEnabled false skips scheduling', () async {
      final service = LocalNotificationService();
      await expectLater(
        service.scheduleForBag(
          makeBag(id: 3, reminderTime: kTestNow.add(const Duration(days: 2))),
          globalEnabled: false,
          now: kTestNow,
        ),
        completes,
      );
    });

    test('scheduleForBag with past reminder time skips scheduling', () async {
      final service = LocalNotificationService();
      await expectLater(
        service.scheduleForBag(
          makeBag(
            id: 4,
            reminderTime: kTestNow.subtract(const Duration(hours: 2)),
          ),
          globalEnabled: true,
          now: kTestNow,
        ),
        completes,
      );
    });

    test('scheduleForBag with null reminder time skips scheduling', () async {
      final service = LocalNotificationService();
      final bag = makeBag(id: 5).copyWith(clearReminderTime: true);
      await expectLater(
        service.scheduleForBag(bag, globalEnabled: true, now: kTestNow),
        completes,
      );
    });
  });
}
