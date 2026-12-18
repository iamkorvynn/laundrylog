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

  group('StatsScreen advanced checks', () {
    testWidgets('renders garment and colour breakdowns plus cost summary',
        (tester) async {
      await pumpLaundryApp(
        tester,
        bags: [
          makeBag(
            id: 1,
            dropOffDate: DateTime(2026, 12, 10),
            collectedDate: DateTime(2026, 12, 12),
            status: LaundryStatus.collected,
            cost: 240,
            items: [
              makeItem(itemType: 'Shirt', count: 4, color: 'White'),
              makeItem(itemType: 'Jeans', count: 2, color: 'Blue'),
            ],
          ),
          makeBag(
            id: 2,
            dropOffDate: DateTime(2026, 11, 20),
            collectedDate: DateTime(2026, 11, 23),
            status: LaundryStatus.collected,
            cost: 160,
            items: [makeItem(itemType: 'Towel', count: 2, color: 'Green')],
          ),
        ],
      );
      await tester.tap(
        find.descendant(
          of: find.byType(NavigationBar),
          matching: find.text('Stats'),
        ),
      );
      await tester.pumpAndSettle();

      await tester.scrollUntilVisible(
        find.text('Most washed items'),
        200,
        scrollable: find.byType(Scrollable).first,
      );
      await tester.pumpAndSettle();
      expect(find.text('Most washed items'), findsOneWidget);

      await tester.scrollUntilVisible(
        find.text('Top garment colours'),
        200,
        scrollable: find.byType(Scrollable).first,
      );
      await tester.pumpAndSettle();
      expect(find.text('Top garment colours'), findsOneWidget);

      await tester.scrollUntilVisible(
        find.text('Cost per bag'),
        200,
        scrollable: find.byType(Scrollable).first,
      );
      await tester.pumpAndSettle();
      expect(find.text('₹200'), findsOneWidget);
      expect(find.text('₹50.00'), findsOneWidget);
    });

    testWidgets('shows positive delta text when more bags than last month',
        (tester) async {
      await pumpLaundryApp(
        tester,
        bags: [
          makeBag(id: 1, dropOffDate: DateTime(2026, 12, 5)),
          makeBag(id: 2, dropOffDate: DateTime(2026, 12, 12)),
          makeBag(id: 3, dropOffDate: DateTime(2026, 11, 5)),
        ],
      );
      await tester.tap(
        find.descendant(
          of: find.byType(NavigationBar),
          matching: find.text('Stats'),
        ),
      );
      await tester.pumpAndSettle();
      expect(find.text('+1 vs last month'), findsOneWidget);
    });

    testWidgets('shows negative delta text when fewer bags than last month',
        (tester) async {
      await pumpLaundryApp(
        tester,
        bags: [
          makeBag(id: 1, dropOffDate: DateTime(2026, 11, 5)),
          makeBag(id: 2, dropOffDate: DateTime(2026, 11, 15)),
        ],
      );
      await tester.tap(
        find.descendant(
          of: find.byType(NavigationBar),
          matching: find.text('Stats'),
        ),
      );
      await tester.pumpAndSettle();
      expect(find.text('-2 vs last month'), findsOneWidget);
    });

    testWidgets('hides FAB on Stats and Settings tabs', (tester) async {
      await pumpLaundryApp(tester);
      await tester.tap(
        find.descendant(
          of: find.byType(NavigationBar),
          matching: find.text('Stats'),
        ),
      );
      await tester.pumpAndSettle();
      final scaleWidget = tester.widget<AnimatedScale>(
        find.byType(AnimatedScale).first,
      );
      expect(scaleWidget.scale, 0.0);
    });
  });
}
