import 'package:flutter_test/flutter_test.dart';
import 'package:laundrylog/core/motion.dart';
import 'package:laundrylog/models/app_settings.dart';
import 'package:laundrylog/models/laundry_status.dart';
import 'package:laundrylog/screens/bag_form_screen.dart';
import 'package:laundrylog/screens/splash_screen.dart';
import 'package:material_ui/material_ui.dart';

import '../helpers/test_fakes.dart';

void main() {
  setUp(() {
    Motion.disableAmbientLoops = true;
  });

  tearDown(() {
    Motion.disableAmbientLoops = false;
  });

  group('Splash and onboarding flow', () {
    testWidgets('SplashScreen renders title and tagline cleanly',
        (tester) async {
      await tester.pumpWidget(wrapWithApp(const SplashScreen()));
      await tester.pumpAndSettle();
      expect(find.text('LaundryLog'), findsOneWidget);
      expect(find.text('Hostel laundry, neatly tracked.'), findsOneWidget);
    });

    testWidgets('first launch shows onboarding with Skip', (tester) async {
      final ctrl = await pumpLaundryApp(
        tester,
        settings: const AppSettings(onboardingCompleted: false),
      );
      expect(find.text('Track every laundry bag'), findsOneWidget);
      expect(find.text('Skip'), findsOneWidget);

      await tester.tap(find.text('Skip'));
      await tester.pumpAndSettle();
      expect(ctrl.settings.onboardingCompleted, isTrue);
      expect(find.text('No active laundry bags'), findsOneWidget);
    });

    testWidgets('advances through all 3 onboarding pages to Get started',
        (tester) async {
      final ctrl = await pumpLaundryApp(
        tester,
        settings: const AppSettings(onboardingCompleted: false),
      );
      await tester.tap(find.text('Continue'));
      await tester.pumpAndSettle();
      expect(find.text('Never miss a pickup'), findsOneWidget);

      await tester.tap(find.text('Continue'));
      await tester.pumpAndSettle();
      expect(find.text('Know your spend & speed'), findsOneWidget);
      expect(find.text('Get started'), findsOneWidget);

      await tester.tap(find.text('Get started'));
      await tester.pumpAndSettle();
      expect(ctrl.settings.onboardingCompleted, isTrue);
    });
  });

  group('BagsScreen interactions', () {
    testWidgets('starts empty with animated empty state CTA', (tester) async {
      await pumpLaundryApp(tester);
      expect(find.text('No active laundry bags'), findsOneWidget);
      expect(find.text('Add laundry bag'), findsOneWidget);
    });

    testWidgets('displays bags, searches, filters, and advances status',
        (tester) async {
      final ctrl = await pumpLaundryApp(
        tester,
        bags: [
          makeBag(
            id: 1,
            bagCode: 'BAG-001',
            title: 'Monday Cottons',
            status: LaundryStatus.queued,
            cost: 120,
          ),
          makeBag(
            id: 2,
            bagCode: 'BAG-002',
            title: 'Hostel Sheets',
            status: LaundryStatus.washing,
            expectedReturnDate: DateTime(2026, 12, 16), // overdue
            cost: 90,
          ),
        ],
      );

      expect(find.text('Monday Cottons'), findsOneWidget);
      expect(find.text('Hostel Sheets'), findsOneWidget);
      expect(find.text('₹210'), findsOneWidget);

      await tester.tap(find.text('Overdue (1)'));
      await tester.pumpAndSettle();
      expect(find.text('Hostel Sheets'), findsOneWidget);
      expect(find.text('Monday Cottons'), findsNothing);

      await tester.tap(find.text('All'));
      await tester.pumpAndSettle();

      await tester.enterText(find.byType(TextField), 'monday');
      await tester.pumpAndSettle();
      expect(find.text('Monday Cottons'), findsOneWidget);
      expect(find.text('Hostel Sheets'), findsNothing);

      await tester.tap(find.text('Start Washing'));
      await tester.pumpAndSettle();
      expect(ctrl.bagById(1)?.status, LaundryStatus.washing);
    });

    testWidgets('shows no-match state and resets filters', (tester) async {
      await pumpLaundryApp(
        tester,
        bags: [makeBag(id: 1, title: 'Cottons')],
      );
      await tester.enterText(find.byType(TextField), 'zzz');
      await tester.pumpAndSettle();
      expect(find.text('No matching bags'), findsOneWidget);
      await tester.tap(find.text('Reset filters'));
      await tester.pumpAndSettle();
      expect(find.text('Cottons'), findsOneWidget);
    });
  });

  group('BagFormScreen validation and creation', () {
    testWidgets('Form is not nested inside a ListView', (tester) async {
      final ctrl = await pumpLaundryApp(tester);
      await tester.pumpWidget(
        wrapWithApp(BagFormScreen(controller: ctrl)),
      );
      await tester.pumpAndSettle();
      final formFinder = find.byType(Form);
      expect(formFinder, findsOneWidget);
      expect(
        find.ancestor(of: formFinder, matching: find.byType(ListView)),
        findsNothing,
      );
    });

    testWidgets('validates required bag label and creates a bag',
        (tester) async {
      final ctrl = await pumpLaundryApp(tester);
      await tester.tap(find.text('New bag'));
      await tester.pumpAndSettle();

      // Scroll to save button without entering title
      await tester.ensureVisible(find.text('Save bag'));
      await tester.tap(find.text('Save bag'));
      await tester.pumpAndSettle();
      expect(find.text('Enter a bag label'), findsOneWidget);

      await tester.enterText(
        find.widgetWithText(TextFormField, 'Bag label *'),
        'Friday Whites',
      );
      await tester.enterText(
        find.widgetWithText(TextFormField, 'Cost (₹)'),
        '150',
      );
      await tester.ensureVisible(find.text('Save bag'));
      await tester.tap(find.text('Save bag'));
      await tester.pumpAndSettle();

      expect(ctrl.allBags.length, 1);
      expect(ctrl.allBags.first.title, 'Friday Whites');
      expect(ctrl.allBags.first.cost, 150);
    });
  });

  group('BagDetailScreen, History, Stats, and Settings', () {
    testWidgets('opens bag detail, advances pipeline, and deletes with undo',
        (tester) async {
      final ctrl = await pumpLaundryApp(
        tester,
        bags: [
          makeBag(
            id: 1,
            bagCode: 'BAG-001',
            title: 'Room Wash',
            status: LaundryStatus.queued,
          ),
        ],
      );

      await tester.tap(find.text('Room Wash'));
      await tester.pumpAndSettle();
      expect(find.text('Dropped off'), findsOneWidget);

      await tester.tap(find.text('Start Washing'));
      await tester.pumpAndSettle();
      expect(ctrl.bagById(1)?.status, LaundryStatus.washing);

      await tester.tap(find.byTooltip('Delete bag'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Delete'));
      await tester.pumpAndSettle();
      expect(ctrl.allBags, isEmpty);

      await tester.tap(find.text('Undo'));
      await tester.pumpAndSettle();
      expect(ctrl.allBags.length, 1);
    });

    testWidgets('HistoryScreen groups past bags and supports Re-wash',
        (tester) async {
      final ctrl = await pumpLaundryApp(
        tester,
        bags: [
          makeBag(
            id: 1,
            bagCode: 'BAG-001',
            title: 'Past Wash',
            status: LaundryStatus.collected,
            collectedDate: DateTime(2026, 12, 10),
            dropOffDate: DateTime(2026, 12, 8),
            cost: 110,
          ),
        ],
      );
      await tester.tap(find.text('History'));
      await tester.pumpAndSettle();
      expect(find.text('December 2026'), findsOneWidget);
      expect(find.text('Past Wash'), findsOneWidget);

      await tester.tap(find.text('Re-wash'));
      await tester.pumpAndSettle();
      expect(ctrl.allBags.length, 2);
    });

    testWidgets('StatsScreen shows empty state then analytics when populated',
        (tester) async {
      await pumpLaundryApp(tester);
      final statsTab = find.descendant(
        of: find.byType(NavigationBar),
        matching: find.text('Stats'),
      );
      await tester.tap(statsTab);
      await tester.pumpAndSettle();
      expect(find.text('No stats yet'), findsOneWidget);

      await pumpLaundryApp(
        tester,
        bags: [
          makeBag(
            id: 1,
            dropOffDate: DateTime(2026, 12, 12),
            collectedDate: DateTime(2026, 12, 14),
            status: LaundryStatus.collected,
            cost: 180,
            items: [makeItem(itemType: 'Shirt', count: 4, color: 'White')],
          ),
        ],
      );
      await tester.tap(statsTab);
      await tester.pumpAndSettle();
      expect(find.text('Bags this month'), findsOneWidget);
      expect(find.text('Avg turnaround'), findsOneWidget);
      await tester.scrollUntilVisible(
        find.text('Monthly spend'),
        200,
        scrollable: find.byType(Scrollable).first,
      );
      expect(find.text('Monthly spend'), findsOneWidget);
      await tester.scrollUntilVisible(
        find.text('Pipeline breakdown'),
        200,
        scrollable: find.byType(Scrollable).first,
      );
      await tester.pumpAndSettle();
      expect(find.text('Pipeline breakdown'), findsOneWidget);
    });

    testWidgets('SettingsScreen updates theme mode, accent, and currency',
        (tester) async {
      final ctrl = await pumpLaundryApp(tester);
      await tester.tap(find.text('Settings'));
      await tester.pumpAndSettle();

      await tester.tap(find.text('Dark'));
      await tester.pumpAndSettle();
      expect(ctrl.settings.themeMode, ThemeMode.dark);

      await tester.tap(find.text('Indigo Wash'));
      await tester.pumpAndSettle();
      expect(ctrl.settings.accentKey, 'indigo_wash');

      await tester.tap(find.text('\$ USD'));
      await tester.pumpAndSettle();
      expect(ctrl.settings.currencySymbol, '\$');
    });

    testWidgets('respects reduced motion without hanging', (tester) async {
      await pumpLaundryApp(
        tester,
        disableAnimations: true,
        bags: [makeBag(id: 1, title: 'Calm Wash')],
      );
      await tester.tap(find.text('Stats'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('History'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Settings'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Bags'));
      await tester.pumpAndSettle();
      expect(find.text('Calm Wash'), findsOneWidget);
    });
  });
}
