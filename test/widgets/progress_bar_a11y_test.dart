import 'package:flutter_test/flutter_test.dart';
import 'package:laundrylog/core/motion.dart';
import 'package:laundrylog/widgets/animated_counters.dart';
import 'package:material_ui/material_ui.dart';

import '../helpers/test_fakes.dart';

void main() {
  setUp(() => Motion.disableAmbientLoops = true);
  tearDown(() => Motion.disableAmbientLoops = false);

  testWidgets('AnimatedProgressBar exposes rounded percentage semantics', (tester) async {
    final handle = tester.ensureSemantics();
    await tester.pumpWidget(
      wrapWithApp(
        const Scaffold(
          body: AnimatedProgressBar(value: 0.75, color: Colors.teal),
        ),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.bySemanticsLabel('75 percent'), findsOneWidget);
    handle.dispose();
  });

  testWidgets('AnimatedProgressBar clamps negative and >1 semantics safely',
      (tester) async {
    final handle = tester.ensureSemantics();
    await tester.pumpWidget(
      wrapWithApp(
        const Scaffold(
          body: Column(
            children: [
              AnimatedProgressBar(value: -1.0, color: Colors.teal),
              AnimatedProgressBar(value: 2.0, color: Colors.teal),
            ],
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.bySemanticsLabel('0 percent'), findsOneWidget);
    expect(find.bySemanticsLabel('100 percent'), findsOneWidget);
    handle.dispose();
  });
}
