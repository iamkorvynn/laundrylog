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

  group('End-to-end LaundryLog user journeys', () {
    testWidgets('create -> advance to collected -> appears in History -> re-wash',
        (tester) async {
      tester.view.physicalSize = const Size(430, 932);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      final ctrl = await pumpLaundryApp(tester);
      await tester.tap(find.text('New bag'));
      await tester.pumpAndSettle();

      await tester.enterText(
        find.widgetWithText(TextFormField, 'Bag label *'),
        'Semester Sheets',
      );
      await tester.enterText(
        find.widgetWithText(TextFormField, 'Cost (₹)'),
        '180',
      );
      await tester.ensureVisible(find.text('Save bag'));
      await tester.tap(find.text('Save bag'));
      await tester.pumpAndSettle();

      expect(find.text('Semester Sheets'), findsOneWidget);
      await tester.tap(find.text('Start Washing'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Mark Ready'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Mark Collected'));
      await tester.pumpAndSettle();

      expect(find.text('No active laundry bags'), findsOneWidget);
      expect(ctrl.allBags.single.status, LaundryStatus.collected);

      await tester.tap(
        find.descendant(
          of: find.byType(NavigationBar),
          matching: find.text('History'),
        ),
      );
      await tester.pumpAndSettle();
      expect(find.text('Semester Sheets'), findsOneWidget);

      await tester.tap(find.text('Re-wash'));
      await tester.pumpAndSettle();
      expect(ctrl.allBags.length, 2);
      expect(ctrl.stats.activeBags, 1);
      expect(ctrl.stats.collectedCount, 1);
    });

    testWidgets('overdue bag appears in Overdue filter until collected',
        (tester) async {
      tester.view.physicalSize = const Size(430, 932);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      final ctrl = await pumpLaundryApp(
        tester,
        bags: [
          makeBag(
            id: 1,
            bagCode: 'OVR-1',
            title: 'Late Cottons',
            expectedReturnDate: DateTime(2026, 12, 15),
            status: LaundryStatus.ready,
          ),
        ],
      );
      await tester.dragUntilVisible(
        find.text('Overdue (1)'),
        find.byType(ListView).first,
        const Offset(-160, 0),
      );
      await tester.pumpAndSettle();
      await tester.tap(find.text('Overdue (1)'));
      await tester.pumpAndSettle();
      expect(find.text('Late Cottons'), findsOneWidget);

      await tester.tap(find.text('Mark Collected'));
      await tester.pumpAndSettle();
      expect(ctrl.stats.overdueCount, 0);
      expect(find.text('No matching bags'), findsOneWidget);
    });

    testWidgets('delete from detail screen and undo restores bag completely',
        (tester) async {
      final ctrl = await pumpLaundryApp(
        tester,
        bags: [
          makeBag(
            id: 1,
            bagCode: 'UND-1',
            title: 'Restore Me',
            items: [makeItem(itemType: 'Kurta', count: 3, color: 'Beige')],
          ),
        ],
      );
      await tester.tap(find.text('Restore Me'));
      await tester.pumpAndSettle();
      await tester.tap(find.byTooltip('Delete bag'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Delete'));
      await tester.pumpAndSettle();
      expect(ctrl.allBags, isEmpty);

      await tester.tap(find.text('Undo'));
      await tester.pumpAndSettle();
      expect(ctrl.allBags.single.title, 'Restore Me');
      expect(ctrl.allBags.single.totalItemCount, 3);
    });

    testWidgets('switching tabs preserves search query on BagsScreen',
        (tester) async {
      await pumpLaundryApp(
        tester,
        bags: [
          makeBag(id: 1, title: 'Alpha Towels'),
          makeBag(id: 2, title: 'Beta Shirts'),
        ],
      );
      await tester.enterText(find.byType(TextField), 'alpha');
      await tester.pumpAndSettle();
      expect(find.text('Beta Shirts'), findsNothing);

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
          matching: find.text('Bags'),
        ),
      );
      await tester.pumpAndSettle();
      expect(find.text('Alpha Towels'), findsOneWidget);
      expect(find.text('Beta Shirts'), findsNothing);
    });
  });
}
