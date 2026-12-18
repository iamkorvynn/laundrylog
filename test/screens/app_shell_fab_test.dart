import 'package:flutter_test/flutter_test.dart';
import 'package:laundrylog/core/motion.dart';
import 'package:material_ui/material_ui.dart';

import '../helpers/test_fakes.dart';

void main() {
  setUp(() => Motion.disableAmbientLoops = true);
  tearDown(() => Motion.disableAmbientLoops = false);

  testWidgets('AppShell keeps FAB visible on History tab', (tester) async {
    await pumpLaundryApp(tester);
    await tester.tap(
      find.descendant(
        of: find.byType(NavigationBar),
        matching: find.text('History'),
      ),
    );
    await tester.pumpAndSettle();
    final scale = tester.widget<AnimatedScale>(
      find.ancestor(
        of: find.byType(FloatingActionButton),
        matching: find.byType(AnimatedScale),
      ),
    );
    expect(scale.scale, 1.0);
  });

  testWidgets('AppShell hides FAB on Settings tab', (tester) async {
    await pumpLaundryApp(tester);
    await tester.tap(
      find.descendant(
        of: find.byType(NavigationBar),
        matching: find.text('Settings'),
      ),
    );
    await tester.pumpAndSettle();
    final scale = tester.widget<AnimatedScale>(
      find.ancestor(
        of: find.byType(FloatingActionButton),
        matching: find.byType(AnimatedScale),
      ),
    );
    expect(scale.scale, 0.0);
  });
}
