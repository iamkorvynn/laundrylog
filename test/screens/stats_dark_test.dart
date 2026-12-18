import 'package:flutter_test/flutter_test.dart';
import 'package:laundrylog/core/motion.dart';
import 'package:laundrylog/models/app_settings.dart';
import 'package:laundrylog/models/laundry_status.dart';
import 'package:material_ui/material_ui.dart';

import '../helpers/test_fakes.dart';

void main() {
  setUp(() => Motion.disableAmbientLoops = true);
  tearDown(() => Motion.disableAmbientLoops = false);

  testWidgets('StatsScreen renders charts and cards cleanly in dark mode',
      (tester) async {
    await pumpLaundryApp(
      tester,
      settings: const AppSettings(
        onboardingCompleted: true,
        themeMode: ThemeMode.dark,
      ),
      bags: [
        makeBag(
          id: 1,
          status: LaundryStatus.collected,
          dropOffDate: DateTime(2026, 12, 10),
          collectedDate: DateTime(2026, 12, 12),
          cost: 210,
        ),
      ],
    );
    await tester.tap(
      find.descendant(
        of: find.byType(NavigationBar),
        matching: find.text('Stats'),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.text('Bags this month'), findsOneWidget);
  });
}
