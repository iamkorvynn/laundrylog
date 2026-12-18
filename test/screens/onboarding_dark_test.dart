import 'package:flutter_test/flutter_test.dart';
import 'package:laundrylog/core/motion.dart';
import 'package:laundrylog/models/app_settings.dart';
import 'package:material_ui/material_ui.dart';

import '../helpers/test_fakes.dart';

void main() {
  setUp(() => Motion.disableAmbientLoops = true);
  tearDown(() => Motion.disableAmbientLoops = false);

  testWidgets('OnboardingScreen renders cleanly in dark mode', (tester) async {
    await pumpLaundryApp(
      tester,
      settings: const AppSettings(
        onboardingCompleted: false,
        themeMode: ThemeMode.dark,
      ),
    );
    expect(find.text('Track every laundry bag'), findsOneWidget);
  });
}
