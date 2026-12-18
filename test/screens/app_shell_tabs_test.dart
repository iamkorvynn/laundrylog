import 'package:flutter_test/flutter_test.dart';
import 'package:laundrylog/core/motion.dart';
import 'package:material_ui/material_ui.dart';

import '../helpers/test_fakes.dart';

void main() {
  setUp(() => Motion.disableAmbientLoops = true);
  tearDown(() => Motion.disableAmbientLoops = false);

  testWidgets('AppShell exposes FAB tooltip and switches all 4 tabs', (tester) async {
    await pumpLaundryApp(tester);
    expect(find.byTooltip('Create new laundry bag'), findsOneWidget);

    for (final tab in ['History', 'Stats', 'Settings', 'Bags']) {
      await tester.tap(
        find.descendant(
          of: find.byType(NavigationBar),
          matching: find.text(tab),
        ),
      );
      await tester.pumpAndSettle();
    }
    expect(find.text('No active laundry bags'), findsOneWidget);
  });
}
