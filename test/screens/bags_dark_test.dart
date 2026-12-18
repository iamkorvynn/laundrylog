import 'package:flutter_test/flutter_test.dart';
import 'package:laundrylog/core/motion.dart';
import 'package:laundrylog/models/app_settings.dart';
import 'package:laundrylog/models/laundry_status.dart';
import 'package:material_ui/material_ui.dart';

import '../helpers/test_fakes.dart';

void main() {
  setUp(() => Motion.disableAmbientLoops = true);
  tearDown(() => Motion.disableAmbientLoops = false);

  testWidgets('BagsScreen displays active bags clearly in dark theme', (tester) async {
    await pumpLaundryApp(
      tester,
      settings: const AppSettings(
        onboardingCompleted: true,
        themeMode: ThemeMode.dark,
      ),
      bags: [
        makeBag(id: 1, title: 'Dark Bag', status: LaundryStatus.ready),
      ],
    );
    expect(find.text('Dark Bag'), findsOneWidget);
    expect(find.text('Mark Collected'), findsOneWidget);
  });
}
