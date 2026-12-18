import 'package:flutter_test/flutter_test.dart';
import 'package:laundrylog/core/motion.dart';
import 'package:laundrylog/models/laundry_status.dart';
import 'package:laundrylog/models/status_history_entry.dart';
import 'package:laundrylog/screens/bag_detail_screen.dart';
import 'package:material_ui/material_ui.dart';

import '../helpers/test_fakes.dart';

void main() {
  setUp(() {
    Motion.disableAmbientLoops = true;
  });

  tearDown(() {
    Motion.disableAmbientLoops = false;
  });

  group('BagDetailScreen edge cases', () {
    testWidgets('shows graceful fallback when bag id does not exist',
        (tester) async {
      final ctrl = await pumpLaundryApp(tester);
      await tester.pumpWidget(
        wrapWithApp(BagDetailScreen(controller: ctrl, bagId: 999)),
      );
      await tester.pumpAndSettle();
      expect(find.text('This bag is no longer available.'), findsOneWidget);
    });

    testWidgets('shows overdue warning banner for overdue active bag',
        (tester) async {
      final ctrl = await pumpLaundryApp(
        tester,
        bags: [
          makeBag(
            id: 1,
            expectedReturnDate: DateTime(2026, 12, 15),
            status: LaundryStatus.washing,
          ),
        ],
      );
      await tester.pumpWidget(
        wrapWithApp(BagDetailScreen(controller: ctrl, bagId: 1)),
      );
      await tester.pumpAndSettle();
      expect(find.textContaining('3 days overdue'), findsOneWidget);
    });

    testWidgets('renders notes, timeline, and average cost per item',
        (tester) async {
      final ctrl = await pumpLaundryApp(
        tester,
        bags: [
          makeBag(
            id: 1,
            cost: 200,
            notes: 'Cold wash only',
            items: [makeItem(itemType: 'Shirt', count: 4, color: 'White')],
            history: [
              StatusHistoryEntry(
                bagId: 1,
                fromStatus: null,
                toStatus: LaundryStatus.queued,
                changedAt: DateTime(2026, 12, 17, 9, 0),
              ),
              StatusHistoryEntry(
                bagId: 1,
                fromStatus: LaundryStatus.queued,
                toStatus: LaundryStatus.washing,
                changedAt: DateTime(2026, 12, 17, 14, 0),
              ),
            ],
          ),
        ],
      );
      await tester.pumpWidget(
        wrapWithApp(BagDetailScreen(controller: ctrl, bagId: 1)),
      );
      await tester.pumpAndSettle();

      await tester.scrollUntilVisible(
        find.text('Average cost per item'),
        200,
        scrollable: find.byType(Scrollable).first,
      );
      expect(find.text('₹50.00'), findsOneWidget);

      await tester.scrollUntilVisible(
        find.text('Cold wash only'),
        200,
        scrollable: find.byType(Scrollable).first,
      );
      expect(find.text('Cold wash only'), findsOneWidget);

      await tester.scrollUntilVisible(
        find.text('Timeline'),
        200,
        scrollable: find.byType(Scrollable).first,
      );
      expect(find.text('Queued → Washing'), findsOneWidget);
      expect(find.text('Created as Queued'), findsOneWidget);
    });

    testWidgets('shows empty garment message when bag has no items',
        (tester) async {
      final ctrl = await pumpLaundryApp(
        tester,
        bags: [makeBag(id: 1, items: const [], cost: 0)],
      );
      await tester.pumpWidget(
        wrapWithApp(BagDetailScreen(controller: ctrl, bagId: 1)),
      );
      await tester.pumpAndSettle();
      await tester.scrollUntilVisible(
        find.text('No individual garments recorded for this bag.'),
        200,
        scrollable: find.byType(Scrollable).first,
      );
      expect(
        find.text('No individual garments recorded for this bag.'),
        findsOneWidget,
      );
    });

    testWidgets('duplicate button creates repeat wash copy', (tester) async {
      final ctrl = await pumpLaundryApp(
        tester,
        bags: [makeBag(id: 1, bagCode: 'BAG-001', title: 'Hostel Wash')],
      );
      await tester.pumpWidget(
        wrapWithApp(BagDetailScreen(controller: ctrl, bagId: 1)),
      );
      await tester.pumpAndSettle();
      await tester.tap(find.byTooltip('Duplicate for next wash'));
      await tester.pumpAndSettle();
      expect(ctrl.allBags.length, 2);
      expect(find.text('Created repeat bag BAG-002'), findsOneWidget);
    });

    testWidgets('hides primary advance CTA for collected bags', (tester) async {
      final ctrl = await pumpLaundryApp(
        tester,
        bags: [
          makeBag(
            id: 1,
            status: LaundryStatus.collected,
            collectedDate: DateTime(2026, 12, 18),
          ),
        ],
      );
      await tester.pumpWidget(
        wrapWithApp(BagDetailScreen(controller: ctrl, bagId: 1)),
      );
      await tester.pumpAndSettle();
      expect(find.byType(FilledButton), findsNothing);
    });

    testWidgets('tapping stepper stage jumps status directly', (tester) async {
      final ctrl = await pumpLaundryApp(
        tester,
        bags: [makeBag(id: 1, status: LaundryStatus.queued)],
      );
      await tester.pumpWidget(
        wrapWithApp(BagDetailScreen(controller: ctrl, bagId: 1)),
      );
      await tester.pumpAndSettle();
      await tester.tap(find.text('Ready').first);
      await tester.pumpAndSettle();
      expect(ctrl.bagById(1)?.status, LaundryStatus.ready);
    });
  });
}
