import 'package:flutter_test/flutter_test.dart';
import 'package:laundrylog/core/motion.dart';
import 'package:laundrylog/widgets/press_scale.dart';
import 'package:material_ui/material_ui.dart';

import '../helpers/test_fakes.dart';

void main() {
  setUp(() => Motion.disableAmbientLoops = true);
  tearDown(() => Motion.disableAmbientLoops = false);

  testWidgets('PressScale executes callback with custom pressedScale', (tester) async {
    var tapped = false;
    await tester.pumpWidget(
      wrapWithApp(
        Scaffold(
          body: PressScale(
            pressedScale: 0.9,
            onTap: () => tapped = true,
            child: const Text('Tactile'),
          ),
        ),
      ),
    );
    await tester.tap(find.text('Tactile'));
    await tester.pumpAndSettle();
    expect(tapped, isTrue);
  });

  testWidgets('PressScale works smoothly when reduced motion is enabled',
      (tester) async {
    var count = 0;
    await tester.pumpWidget(
      wrapWithApp(
        disableAnimations: true,
        Scaffold(
          body: PressScale(
            onTap: () => count++,
            child: const Text('Calm tap'),
          ),
        ),
      ),
    );
    await tester.tap(find.text('Calm tap'));
    expect(count, 1);
  });
}
