import 'package:flutter_test/flutter_test.dart';
import 'package:laundrylog/core/motion.dart';
import 'package:laundrylog/models/app_settings.dart';
import 'package:material_ui/material_ui.dart';

import '../helpers/test_fakes.dart';

void main() {
  setUp(() {
    Motion.disableAmbientLoops = true;
  });

  tearDown(() {
    Motion.disableAmbientLoops = false;
  });

  group('SettingsScreen advanced interactions', () {
    Future<void> openSettings(WidgetTester tester) async {
      await tester.tap(
        find.descendant(
          of: find.byType(NavigationBar),
          matching: find.text('Settings'),
        ),
      );
      await tester.pumpAndSettle();
    }

    testWidgets('adjusts default turnaround days with stepper buttons',
        (tester) async {
      final ctrl = await pumpLaundryApp(
        tester,
        settings: const AppSettings(
          onboardingCompleted: true,
          defaultTurnaroundDays: 2,
        ),
      );
      await openSettings(tester);
      await tester.scrollUntilVisible(
        find.byTooltip('Increase turnaround'),
        200,
        scrollable: find.byType(Scrollable).first,
      );
      await tester.tap(find.byTooltip('Increase turnaround'));
      await tester.pumpAndSettle();
      expect(ctrl.settings.defaultTurnaroundDays, 3);

      await tester.tap(find.byTooltip('Decrease turnaround'));
      await tester.pumpAndSettle();
      expect(ctrl.settings.defaultTurnaroundDays, 2);
    });

    testWidgets('saves default vendor via check button', (tester) async {
      tester.view.physicalSize = const Size(430, 932);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);
      final ctrl = await pumpLaundryApp(tester);
      await openSettings(tester);
      await tester.scrollUntilVisible(
        find.byType(TextField),
        120,
        scrollable: find.byType(Scrollable).first,
      );
      await tester.pumpAndSettle();
      await tester.enterText(find.byType(TextField), 'Hostel 4 Wash');
      await tester.pumpAndSettle();
      await tester.tap(find.byTooltip('Save default vendor'));
      await tester.pumpAndSettle();
      expect(ctrl.settings.defaultVendor, 'Hostel 4 Wash');
      expect(find.text('Default vendor saved'), findsOneWidget);
    });

    testWidgets('toggles pickup reminders switch and sends test notification',
        (tester) async {
      final ctrl = await pumpLaundryApp(tester);
      await openSettings(tester);
      await tester.scrollUntilVisible(
        find.text('Enable pickup reminders'),
        200,
        scrollable: find.byType(Scrollable).first,
      );
      await tester.tap(find.text('Enable pickup reminders'));
      await tester.pumpAndSettle();
      expect(ctrl.settings.notificationsEnabled, isFalse);

      await tester.scrollUntilVisible(
        find.text('Send test notification'),
        200,
        scrollable: find.byType(Scrollable).first,
      );
      await tester.tap(find.text('Send test notification'));
      await tester.pumpAndSettle();
      expect(find.text('Test reminder sent'), findsOneWidget);
    });

    testWidgets('replays onboarding from settings', (tester) async {
      final ctrl = await pumpLaundryApp(tester);
      await openSettings(tester);
      await tester.scrollUntilVisible(
        find.text('Replay onboarding'),
        200,
        scrollable: find.byType(Scrollable).first,
      );
      await tester.drag(find.byType(Scrollable).first, const Offset(0, -180));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Replay onboarding'));
      await tester.pumpAndSettle();
      expect(ctrl.settings.onboardingCompleted, isFalse);
      expect(find.text('Track every laundry bag'), findsOneWidget);
    });

    testWidgets('clears all laundry records after double confirmation',
        (tester) async {
      final ctrl = await pumpLaundryApp(
        tester,
        bags: [makeBag(id: 1, title: 'To Wipe')],
      );
      await openSettings(tester);
      await tester.scrollUntilVisible(
        find.text('Clear all laundry records'),
        200,
        scrollable: find.byType(Scrollable).first,
      );
      await tester.drag(find.byType(Scrollable).first, const Offset(0, -180));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Clear all laundry records'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Clear all'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Delete everything'));
      await tester.pumpAndSettle();
      expect(ctrl.allBags, isEmpty);
      expect(find.text('All local laundry records cleared'), findsOneWidget);
    });

    testWidgets('shows storage count summary for saved bags', (tester) async {
      await pumpLaundryApp(
        tester,
        bags: [
          makeBag(id: 1, items: [makeItem(count: 3)]),
          makeBag(id: 2, items: [makeItem(count: 4)]),
        ],
      );
      await openSettings(tester);
      await tester.scrollUntilVisible(
        find.text('100% local SQLite storage'),
        200,
        scrollable: find.byType(Scrollable).first,
      );
      expect(find.text('2 bags · 7 items stored on this device'), findsOneWidget);
    });
  });
}
