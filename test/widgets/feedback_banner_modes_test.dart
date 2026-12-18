import 'package:flutter_test/flutter_test.dart';
import 'package:laundrylog/core/motion.dart';
import 'package:laundrylog/widgets/feedback_banner.dart';
import 'package:material_ui/material_ui.dart';

import '../helpers/test_fakes.dart';

void main() {
  setUp(() => Motion.disableAmbientLoops = true);
  tearDown(() => Motion.disableAmbientLoops = false);

  testWidgets('ShakeOnTrigger is a no-op under reduced motion', (tester) async {
    await tester.pumpWidget(
      wrapWithApp(
        disableAnimations: true,
        const Scaffold(
          body: ShakeOnTrigger(triggerCount: 0, child: Text('Save')),
        ),
      ),
    );
    await tester.pumpWidget(
      wrapWithApp(
        disableAnimations: true,
        const Scaffold(
          body: ShakeOnTrigger(triggerCount: 1, child: Text('Save')),
        ),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.text('Save'), findsOneWidget);
  });

  testWidgets('showFeedbackSnackBar renders safely in dark mode', (tester) async {
    await tester.pumpWidget(
      wrapWithApp(
        brightness: Brightness.dark,
        Scaffold(
          body: Builder(
            builder: (context) => ElevatedButton(
              onPressed: () => showFeedbackSnackBar(context, message: 'Updated'),
              child: const Text('Notify'),
            ),
          ),
        ),
      ),
    );
    await tester.tap(find.text('Notify'));
    await tester.pumpAndSettle();
    expect(find.text('Updated'), findsOneWidget);
  });
}
