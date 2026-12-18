import 'package:flutter_test/flutter_test.dart';
import 'package:laundrylog/core/motion.dart';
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

  group('HistoryScreen advanced interactions', () {
    testWidgets('shows empty state when no collected bags exist',
        (tester) async {
      await pumpLaundryApp(tester);
      await tester.tap(
        find.descendant(
          of: find.byType(NavigationBar),
          matching: find.text('History'),
        ),
      );
      await tester.pumpAndSettle();
      expect(find.text('No past bags yet'), findsOneWidget);
    });

    testWidgets('groups collected bags across multiple months with totals',
        (tester) async {
      await pumpLaundryApp(
        tester,
        bags: [
          makeBag(
            id: 1,
            title: 'Dec Wash',
            status: LaundryStatus.collected,
            dropOffDate: DateTime(2026, 12, 10),
            collectedDate: DateTime(2026, 12, 12),
            cost: 150,
          ),
          makeBag(
            id: 2,
            title: 'Nov Wash',
            status: LaundryStatus.collected,
            dropOffDate: DateTime(2026, 11, 5),
            collectedDate: DateTime(2026, 11, 7),
            cost: 220,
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
      expect(find.text('December 2026'), findsOneWidget);
      expect(find.text('November 2026'), findsOneWidget);
      expect(find.text('1 bag · ₹150'), findsOneWidget);
      expect(find.text('1 bag · ₹220'), findsOneWidget);
    });

    testWidgets('filters history by Last month date chip', (tester) async {
      await pumpLaundryApp(
        tester,
        bags: [
          makeBag(
            id: 1,
            title: 'Dec Load',
            status: LaundryStatus.collected,
            collectedDate: DateTime(2026, 12, 12),
          ),
          makeBag(
            id: 2,
            title: 'Nov Load',
            status: LaundryStatus.collected,
            collectedDate: DateTime(2026, 11, 8),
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
      await tester.tap(find.widgetWithText(FilterChip, 'Last month'));
      await tester.pumpAndSettle();
      expect(find.text('Nov Load'), findsOneWidget);
      expect(find.text('Dec Load'), findsNothing);
    });

    testWidgets('shows no-match state and resets filters', (tester) async {
      await pumpLaundryApp(
        tester,
        bags: [
          makeBag(
            id: 1,
            title: 'Collected Load',
            status: LaundryStatus.collected,
            collectedDate: DateTime(2026, 12, 12),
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
      await tester.enterText(find.byType(TextField), 'missing');
      await tester.pumpAndSettle();
      expect(find.text('No bags in this range'), findsOneWidget);
      await tester.tap(find.text('Reset filters'));
      await tester.pumpAndSettle();
      expect(find.text('Collected Load'), findsOneWidget);
    });

    testWidgets('opens sort sheet for history', (tester) async {
      await pumpLaundryApp(
        tester,
        bags: [
          makeBag(
            id: 1,
            title: 'Old Load',
            status: LaundryStatus.collected,
            dropOffDate: DateTime(2026, 12, 1),
            collectedDate: DateTime(2026, 12, 3),
            cost: 80,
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
      await tester.tap(find.byTooltip('Sort history'));
      await tester.pumpAndSettle();
      expect(find.text('Sort history'), findsOneWidget);
      await tester.tap(find.text('Lowest cost'));
      await tester.pumpAndSettle();
      expect(find.text('Old Load'), findsOneWidget);
    });
  });
}
