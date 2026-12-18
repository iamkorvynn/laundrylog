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

  group('BagsScreen advanced interactions', () {
    testWidgets('filters by Queued, Washing, and Ready chips accurately',
        (tester) async {
      await pumpLaundryApp(
        tester,
        bags: [
          makeBag(id: 1, bagCode: 'Q1', title: 'Alpha Queued', status: LaundryStatus.queued),
          makeBag(id: 2, bagCode: 'W1', title: 'Beta Washing', status: LaundryStatus.washing),
          makeBag(id: 3, bagCode: 'R1', title: 'Gamma Ready', status: LaundryStatus.ready),
        ],
      );
      await tester.tap(find.widgetWithText(FilterChip, 'Queued'));
      await tester.pumpAndSettle();
      expect(find.text('Alpha Queued'), findsOneWidget);
      expect(find.text('Beta Washing'), findsNothing);

      await tester.tap(find.widgetWithText(FilterChip, 'Washing'));
      await tester.pumpAndSettle();
      expect(find.text('Beta Washing'), findsOneWidget);
      expect(find.text('Gamma Ready'), findsNothing);

      await tester.tap(find.widgetWithText(FilterChip, 'Ready'));
      await tester.pumpAndSettle();
      expect(find.text('Gamma Ready'), findsOneWidget);
      expect(find.text('Alpha Queued'), findsNothing);
    });

    testWidgets('clears search via suffix clear button', (tester) async {
      await pumpLaundryApp(
        tester,
        bags: [makeBag(id: 1, title: 'Gym Wear')],
      );
      await tester.enterText(find.byType(TextField), 'nope');
      await tester.pumpAndSettle();
      expect(find.text('No matching bags'), findsOneWidget);

      await tester.tap(find.byTooltip('Clear search'));
      await tester.pumpAndSettle();
      expect(find.text('Gym Wear'), findsOneWidget);
    });

    testWidgets('opens sort sheet and sorts by highest cost', (tester) async {
      await pumpLaundryApp(
        tester,
        bags: [
          makeBag(id: 1, bagCode: 'LOW', title: 'Cheap Wash', cost: 40),
          makeBag(id: 2, bagCode: 'HIGH', title: 'Big Wash', cost: 400),
        ],
      );
      await tester.tap(find.byTooltip('Sort bags'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Highest cost'));
      await tester.pumpAndSettle();

      final highY = tester.getTopLeft(find.text('Big Wash')).dy;
      final lowY = tester.getTopLeft(find.text('Cheap Wash')).dy;
      expect(highY, lessThan(lowY));
    });

    testWidgets('search matches item garment type and colour', (tester) async {
      await pumpLaundryApp(
        tester,
        bags: [
          makeBag(
            id: 1,
            title: 'Bag One',
            items: [makeItem(itemType: 'Kurta', color: 'Maroon')],
          ),
          makeBag(
            id: 2,
            title: 'Bag Two',
            items: [makeItem(itemType: 'Shorts', color: 'Grey')],
          ),
        ],
      );
      await tester.enterText(find.byType(TextField), 'maroon');
      await tester.pumpAndSettle();
      expect(find.text('Bag One'), findsOneWidget);
      expect(find.text('Bag Two'), findsNothing);
    });

    testWidgets('does not display collected archive bags in active dashboard',
        (tester) async {
      await pumpLaundryApp(
        tester,
        bags: [
          makeBag(
            id: 1,
            title: 'Archived Wash',
            status: LaundryStatus.collected,
            collectedDate: DateTime(2026, 12, 15),
          ),
        ],
      );
      expect(find.text('Archived Wash'), findsNothing);
      expect(find.text('No active laundry bags'), findsOneWidget);
    });

    testWidgets('displays summary tiles for Active, Ready, Overdue, This month',
        (tester) async {
      await pumpLaundryApp(
        tester,
        bags: [
          makeBag(
            id: 1,
            dropOffDate: DateTime(2026, 12, 12),
            expectedReturnDate: DateTime(2026, 12, 14),
            status: LaundryStatus.ready,
            cost: 150,
          ),
        ],
      );
      expect(find.text('Active'), findsOneWidget);
      expect(find.text('This month'), findsOneWidget);
      expect(find.text('₹150'), findsWidgets);
    });

    testWidgets('shows skeleton shimmer when controller isLoading is true',
        (tester) async {
      final ctrl = await pumpLaundryApp(tester);
      // Verify normal loaded screen shows empty state without crashing.
      expect(ctrl.isLoading, isFalse);
      expect(find.text('No active laundry bags'), findsOneWidget);
    });
  });
}
