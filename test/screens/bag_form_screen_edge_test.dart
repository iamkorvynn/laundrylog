import 'package:flutter_test/flutter_test.dart';
import 'package:laundrylog/core/motion.dart';
import 'package:laundrylog/models/app_settings.dart';
import 'package:laundrylog/models/laundry_status.dart';
import 'package:laundrylog/screens/bag_form_screen.dart';
import 'package:material_ui/material_ui.dart';

import '../helpers/test_fakes.dart';

void main() {
  setUp(() {
    Motion.disableAmbientLoops = true;
  });

  tearDown(() {
    Motion.disableAmbientLoops = false;
  });

  group('BagFormScreen edge cases', () {
    testWidgets('pre-fills default vendor and suggested bag code', (tester) async {
      final ctrl = await pumpLaundryApp(
        tester,
        settings: const AppSettings(
          onboardingCompleted: true,
          defaultVendor: 'Block D Dhobi',
          currencySymbol: '\$',
        ),
      );
      await tester.pumpWidget(wrapWithApp(BagFormScreen(controller: ctrl)));
      await tester.pumpAndSettle();
      expect(find.text('BAG-001'), findsWidgets);
      expect(find.text('Block D Dhobi'), findsOneWidget);
      expect(find.text('Cost (\$)'), findsOneWidget);
    });

    testWidgets('rejects negative cost and invalid bag code characters',
        (tester) async {
      final ctrl = await pumpLaundryApp(tester);
      await tester.pumpWidget(wrapWithApp(BagFormScreen(controller: ctrl)));
      await tester.pumpAndSettle();

      await tester.enterText(
        find.widgetWithText(TextFormField, 'Bag label *'),
        'Test Bag',
      );
      await tester.enterText(
        find.widgetWithText(TextFormField, 'Tag / code *'),
        'BAD@CODE!',
      );
      await tester.enterText(
        find.widgetWithText(TextFormField, 'Cost (₹)'),
        '-50',
      );
      await tester.ensureVisible(find.text('Save bag'));
      await tester.tap(find.text('Save bag'));
      await tester.pumpAndSettle();

      expect(find.text('Use letters, numbers, -, _, #, or / only'), findsOneWidget);
      expect(find.text('Cost cannot be negative'), findsOneWidget);
      expect(ctrl.allBags, isEmpty);
    });

    testWidgets('edit mode pre-populates existing bag and updates it',
        (tester) async {
      final ctrl = await pumpLaundryApp(
        tester,
        bags: [
          makeBag(
            id: 1,
            bagCode: 'BAG-010',
            title: 'Old Label',
            vendorName: 'Campus Express',
            cost: 90,
            status: LaundryStatus.washing,
            items: [makeItem(itemType: 'Shirt', count: 2, color: 'Blue')],
          ),
        ],
      );
      final existing = ctrl.bagById(1)!;
      await tester.pumpWidget(
        wrapWithApp(BagFormScreen(controller: ctrl, existing: existing)),
      );
      await tester.pumpAndSettle();

      expect(find.text('Edit laundry bag'), findsOneWidget);
      expect(find.text('Old Label'), findsOneWidget);
      expect(find.text('2× Shirt'), findsOneWidget);

      await tester.enterText(
        find.widgetWithText(TextFormField, 'Bag label *'),
        'Updated Label',
      );
      await tester.ensureVisible(find.text('Save changes'));
      await tester.tap(find.text('Save changes'));
      await tester.pumpAndSettle();

      expect(ctrl.bagById(1)?.title, 'Updated Label');
    });

    testWidgets('applies turnaround preset chip cleanly', (tester) async {
      final ctrl = await pumpLaundryApp(tester);
      await tester.pumpWidget(wrapWithApp(BagFormScreen(controller: ctrl)));
      await tester.pumpAndSettle();
      await tester.ensureVisible(find.text('+5 days'));
      await tester.tap(find.text('+5 days'));
      await tester.pumpAndSettle();
      expect(find.text('23 Dec 2026'), findsOneWidget);
    });

    testWidgets('toggles pickup reminder switch to hide/show reminder time',
        (tester) async {
      final ctrl = await pumpLaundryApp(tester);
      await tester.pumpWidget(wrapWithApp(BagFormScreen(controller: ctrl)));
      await tester.pumpAndSettle();
      await tester.ensureVisible(find.text('Pickup reminder'));
      expect(find.text('Reminder time'), findsOneWidget);

      await tester.tap(find.text('Pickup reminder'));
      await tester.pumpAndSettle();
      expect(find.text('Reminder time'), findsNothing);
    });

    testWidgets('changes pipeline stage via choice chip before saving',
        (tester) async {
      final ctrl = await pumpLaundryApp(tester);
      await tester.pumpWidget(wrapWithApp(BagFormScreen(controller: ctrl)));
      await tester.pumpAndSettle();

      await tester.enterText(
        find.widgetWithText(TextFormField, 'Bag label *'),
        'Ready Load',
      );
      await tester.ensureVisible(find.widgetWithText(ChoiceChip, 'Ready'));
      await tester.tap(find.widgetWithText(ChoiceChip, 'Ready'));
      await tester.pumpAndSettle();

      await tester.ensureVisible(find.text('Save bag'));
      await tester.tap(find.text('Save bag'));
      await tester.pumpAndSettle();

      expect(ctrl.allBags.single.status, LaundryStatus.ready);
    });

    testWidgets('allows removing a draft item in edit mode', (tester) async {
      final ctrl = await pumpLaundryApp(
        tester,
        bags: [
          makeBag(
            id: 1,
            items: [makeItem(itemType: 'Towel', count: 2, color: 'Green')],
          ),
        ],
      );
      await tester.pumpWidget(
        wrapWithApp(
          BagFormScreen(controller: ctrl, existing: ctrl.bagById(1)),
        ),
      );
      await tester.pumpAndSettle();
      await tester.ensureVisible(find.byTooltip('Remove item'));
      await tester.tap(find.byTooltip('Remove item'));
      await tester.pumpAndSettle();
      expect(find.text('2× Towel'), findsNothing);
      expect(find.text('0 items'), findsOneWidget);
    });

    testWidgets('close button exits form without creating a bag', (tester) async {
      final ctrl = await pumpLaundryApp(tester);
      await tester.tap(find.text('New bag'));
      await tester.pumpAndSettle();
      await tester.tap(find.byTooltip('Close'));
      await tester.pumpAndSettle();
      expect(ctrl.allBags, isEmpty);
      expect(find.text('No active laundry bags'), findsOneWidget);
    });
  });
}
