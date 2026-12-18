import 'package:flutter_test/flutter_test.dart';
import 'package:laundrylog/core/motion.dart';
import 'package:laundrylog/models/laundry_status.dart';
import 'package:laundrylog/widgets/status_badge.dart';
import 'package:material_ui/material_ui.dart';

import '../helpers/test_fakes.dart';

void main() {
  setUp(() => Motion.disableAmbientLoops = true);
  tearDown(() => Motion.disableAmbientLoops = false);

  testWidgets('StatusBadge updates label when status prop changes', (tester) async {
    await tester.pumpWidget(
      wrapWithApp(const Scaffold(body: StatusBadge(status: LaundryStatus.queued))),
    );
    await tester.pumpAndSettle();
    expect(find.text('Queued'), findsOneWidget);

    await tester.pumpWidget(
      wrapWithApp(const Scaffold(body: StatusBadge(status: LaundryStatus.collected))),
    );
    await tester.pumpAndSettle();
    expect(find.text('Collected'), findsOneWidget);
  });

  testWidgets('OverdueBadge uses 1d overdue for 0 or negative day fallback',
      (tester) async {
    await tester.pumpWidget(
      wrapWithApp(const Scaffold(body: OverdueBadge(overdueDays: 0))),
    );
    await tester.pumpAndSettle();
    expect(find.text('1d overdue'), findsOneWidget);
  });
}
