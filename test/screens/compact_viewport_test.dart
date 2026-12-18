import 'package:flutter_test/flutter_test.dart';
import 'package:laundrylog/core/motion.dart';
import 'package:laundrylog/models/app_settings.dart';
import 'package:laundrylog/models/laundry_status.dart';
import 'package:material_ui/material_ui.dart';

import '../helpers/test_fakes.dart';

void main() {
  setUp(() {
    Motion.disableAmbientLoops = true;
  });

  tearDown(() {
    Motion.disableAmbientLoops = false;
  });

  group('Compact viewport (360x640) overflow regression tests', () {
    void setCompact(WidgetTester tester) {
      tester.view.physicalSize = const Size(360, 640);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);
    }

    testWidgets('OnboardingScreen fits compact phone viewport without overflow',
        (tester) async {
      setCompact(tester);
      await pumpLaundryApp(
        tester,
        settings: const AppSettings(onboardingCompleted: false),
      );
      expect(find.text('Track every laundry bag'), findsOneWidget);
      await tester.tap(find.text('Continue'));
      await tester.pumpAndSettle();
      expect(find.text('Never miss a pickup'), findsOneWidget);
      await tester.tap(find.text('Continue'));
      await tester.pumpAndSettle();
      expect(find.text('Know your spend & speed'), findsOneWidget);
    });

    testWidgets('Empty BagsScreen fits compact viewport without overflow',
        (tester) async {
      setCompact(tester);
      await pumpLaundryApp(tester);
      expect(find.text('No active laundry bags'), findsOneWidget);
    });

    testWidgets('Populated BagsScreen fits compact viewport without overflow',
        (tester) async {
      setCompact(tester);
      await pumpLaundryApp(
        tester,
        bags: [
          makeBag(
            id: 1,
            bagCode: 'BAG-101',
            title: 'Very Long Weekly Hostel Cotton Wash Load',
            vendorName: 'Campus Express Dhobi Block B',
            expectedReturnDate: DateTime(2026, 12, 15),
            status: LaundryStatus.washing,
            cost: 1250,
            items: [
              makeItem(itemType: 'Shirt', count: 5, color: 'White'),
              makeItem(itemType: 'Jeans', count: 2, color: 'Navy'),
              makeItem(itemType: 'Towel', count: 2, color: 'Green'),
            ],
          ),
        ],
      );
      expect(find.text('BAG-101'), findsOneWidget);
    });

    testWidgets('HistoryScreen, StatsScreen, SettingsScreen fit compact viewport',
        (tester) async {
      setCompact(tester);
      await pumpLaundryApp(
        tester,
        bags: [
          makeBag(
            id: 1,
            status: LaundryStatus.collected,
            dropOffDate: DateTime(2026, 12, 10),
            collectedDate: DateTime(2026, 12, 12),
            cost: 180,
          ),
        ],
      );
      await tester.tap(
        find.descendant(
          of: find.byType(NavigationBar),
          matching: find.text('History'),
        ),
      );
      await tester.pumpAndSettle();
      await tester.tap(
        find.descendant(
          of: find.byType(NavigationBar),
          matching: find.text('Stats'),
        ),
      );
      await tester.pumpAndSettle();
      await tester.tap(
        find.descendant(
          of: find.byType(NavigationBar),
          matching: find.text('Settings'),
        ),
      );
      await tester.pumpAndSettle();
      expect(find.text('Appearance'), findsOneWidget);
    });
  });
}
