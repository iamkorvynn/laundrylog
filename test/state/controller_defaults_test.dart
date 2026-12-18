import 'package:flutter_test/flutter_test.dart';
import 'package:laundrylog/state/app_controller.dart';

import '../helpers/test_fakes.dart';

void main() {
  test('AppController activeSearchQuery and historySearchQuery default empty',
      () async {
    final controller = AppController(
      repository: InMemoryLaundryRepository(),
      reminders: RecordingReminderService(),
      clock: () => kTestNow,
    );
    await controller.initialize();
    expect(controller.activeSearchQuery, isEmpty);
    expect(controller.historySearchQuery, isEmpty);
    expect(controller.filteredActiveBags, isEmpty);
    expect(controller.filteredHistoryBags, isEmpty);
  });
}
