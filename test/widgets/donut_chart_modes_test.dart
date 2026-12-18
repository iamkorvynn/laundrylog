import 'package:flutter_test/flutter_test.dart';
import 'package:laundrylog/core/motion.dart';
import 'package:laundrylog/models/laundry_status.dart';
import 'package:laundrylog/widgets/status_donut_chart.dart';
import 'package:material_ui/material_ui.dart';

import '../helpers/test_fakes.dart';

void main() {
  setUp(() => Motion.disableAmbientLoops = true);
  tearDown(() => Motion.disableAmbientLoops = false);

  testWidgets('StatusDonutChart handles single-segment 100 percent distribution',
      (tester) async {
    await tester.pumpWidget(
      wrapWithApp(
        const Scaffold(
          body: StatusDonutChart(
            counts: {LaundryStatus.ready: 5},
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.text('5'), findsOneWidget);
    expect(find.text('bags'), findsOneWidget);
  });

  testWidgets('StatusDonutChart renders cleanly under reduced motion',
      (tester) async {
    await tester.pumpWidget(
      wrapWithApp(
        disableAnimations: true,
        const Scaffold(
          body: StatusDonutChart(
            counts: {LaundryStatus.queued: 2, LaundryStatus.collected: 3},
          ),
        ),
      ),
    );
    expect(find.text('5'), findsOneWidget);
  });
}
