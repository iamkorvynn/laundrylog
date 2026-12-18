import 'package:flutter_test/flutter_test.dart';
import 'package:laundrylog/state/app_controller.dart';

import '../helpers/test_fakes.dart';

void main() {
  test('AppController clearError is a no-op when no error exists', () async {
    final controller = AppController(
      repository: InMemoryLaundryRepository(),
      reminders: RecordingReminderService(),
      clock: () => kTestNow,
    );
    await controller.initialize();
    var ticks = 0;
    controller.addListener(() => ticks++);
    controller.clearError();
    expect(ticks, 0);
  });
}
