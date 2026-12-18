import 'package:flutter_test/flutter_test.dart';
import 'package:laundrylog/core/motion.dart';
import 'package:laundrylog/screens/splash_screen.dart';
import 'package:material_ui/material_ui.dart';

import '../helpers/test_fakes.dart';

void main() {
  setUp(() => Motion.disableAmbientLoops = true);
  tearDown(() => Motion.disableAmbientLoops = false);

  testWidgets('SplashScreen renders cleanly in dark mode', (tester) async {
    await tester.pumpWidget(
      wrapWithApp(brightness: Brightness.dark, const SplashScreen()),
    );
    await tester.pumpAndSettle();
    expect(find.text('LaundryLog'), findsOneWidget);
  });

  testWidgets('SplashScreen skips entrance animations under reduced motion',
      (tester) async {
    await tester.pumpWidget(
      wrapWithApp(disableAnimations: true, const SplashScreen()),
    );
    expect(find.text('LaundryLog'), findsOneWidget);
  });
}
