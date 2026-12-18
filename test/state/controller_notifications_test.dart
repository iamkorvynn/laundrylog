import 'package:flutter_test/flutter_test.dart';
import 'package:laundrylog/state/app_controller.dart';

import '../helpers/test_fakes.dart';

void main() {
  test('AppController notifies listeners on search and filter changes', () async {
    final controller = AppController(
      repository: InMemoryLaundryRepository(),
      reminders: RecordingReminderService(),
      clock: () => kTestNow,
    );
    await controller.initialize();
    var ticks = 0;
    controller.addListener(() => ticks++);

    controller.setActiveSearch('shirt');
    controller.setHistorySearch('jeans');
    expect(ticks, 2);
  });
}
