import 'package:flutter_test/flutter_test.dart';
import 'package:laundrylog/core/motion.dart';
import 'package:laundrylog/models/app_settings.dart';
import 'package:material_ui/material_ui.dart';

import '../helpers/test_fakes.dart';

void main() {
  setUp(() => Motion.disableAmbientLoops = true);
  tearDown(() => Motion.disableAmbientLoops = false);

  testWidgets('OnboardingScreen exposes step semantics on progress dots',
      (tester) async {
    final handle = tester.ensureSemantics();
    await pumpLaundryApp(
      tester,
      settings: const AppSettings(onboardingCompleted: false),
    );
    expect(find.bySemanticsLabel('Onboarding step 1 of 3'), findsOneWidget);
    await tester.tap(find.text('Continue'));
    await tester.pumpAndSettle();
    expect(find.bySemanticsLabel('Onboarding step 2 of 3'), findsOneWidget);
    handle.dispose();
  });
}
