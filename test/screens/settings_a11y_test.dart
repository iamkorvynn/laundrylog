import 'package:flutter_test/flutter_test.dart';
import 'package:laundrylog/core/motion.dart';
import 'package:laundrylog/models/app_settings.dart';
import 'package:material_ui/material_ui.dart';

import '../helpers/test_fakes.dart';

void main() {
  setUp(() => Motion.disableAmbientLoops = true);
  tearDown(() => Motion.disableAmbientLoops = false);

  testWidgets('SettingsScreen disables clear-all action when database empty',
      (tester) async {
    await pumpLaundryApp(tester);
    await tester.tap(
      find.descendant(
        of: find.byType(NavigationBar),
        matching: find.text('Settings'),
      ),
    );
    await tester.pumpAndSettle();
    await tester.scrollUntilVisible(
      find.text('Clear all laundry records'),
      200,
      scrollable: find.byType(Scrollable).first,
    );
    final tile = tester.widget<ListTile>(
      find.ancestor(
        of: find.text('Clear all laundry records'),
        matching: find.byType(ListTile),
      ),
    );
    expect(tile.enabled, isFalse);
  });

  testWidgets('SettingsScreen renders accent colour semantics cleanly',
      (tester) async {
    final handle = tester.ensureSemantics();
    await pumpLaundryApp(
      tester,
      settings: const AppSettings(
        onboardingCompleted: true,
        accentKey: 'fresh_sage',
      ),
    );
    await tester.tap(
      find.descendant(
        of: find.byType(NavigationBar),
        matching: find.text('Settings'),
      ),
    );
    await tester.pumpAndSettle();
    expect(
      find.bySemanticsLabel(RegExp('Fresh Sage accent colour')),
      findsOneWidget,
    );
    handle.dispose();
  });
}
