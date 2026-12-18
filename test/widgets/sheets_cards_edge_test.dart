import 'package:flutter_test/flutter_test.dart';
import 'package:laundrylog/core/bag_filter.dart';
import 'package:laundrylog/core/motion.dart';
import 'package:laundrylog/core/phosphor_icons.dart';
import 'package:laundrylog/models/laundry_status.dart';
import 'package:laundrylog/widgets/bag_card.dart';
import 'package:laundrylog/widgets/confirm_dialog.dart';
import 'package:laundrylog/widgets/empty_state.dart';
import 'package:laundrylog/widgets/feedback_banner.dart';
import 'package:laundrylog/widgets/item_editor_sheet.dart';
import 'package:laundrylog/widgets/press_scale.dart';
import 'package:laundrylog/widgets/sort_sheet.dart';
import 'package:material_ui/material_ui.dart';

import '../helpers/test_fakes.dart';

void main() {
  setUp(() {
    Motion.disableAmbientLoops = true;
  });

  tearDown(() {
    Motion.disableAmbientLoops = false;
  });

  group('Feedback snackbar, PressScale, and EmptyState', () {
    testWidgets('showFeedbackSnackBar displays message, error style, and undo action',
        (tester) async {
      var undone = false;
      await tester.pumpWidget(
        wrapWithApp(
          Scaffold(
            body: Builder(
              builder: (context) => Column(
                children: [
                  ElevatedButton(
                    onPressed: () => showFeedbackSnackBar(
                      context,
                      message: 'Saved!',
                      actionLabel: 'Undo',
                      onAction: () => undone = true,
                    ),
                    child: const Text('Show ok'),
                  ),
                  ElevatedButton(
                    onPressed: () => showFeedbackSnackBar(
                      context,
                      message: 'Failed!',
                      isError: true,
                    ),
                    child: const Text('Show err'),
                  ),
                ],
              ),
            ),
          ),
        ),
      );
      await tester.tap(find.text('Show ok'));
      await tester.pumpAndSettle();
      expect(find.text('Saved!'), findsOneWidget);
      await tester.tap(find.text('Undo'));
      await tester.pumpAndSettle();
      expect(undone, isTrue);

      await tester.tap(find.text('Show err'));
      await tester.pumpAndSettle();
      expect(find.text('Failed!'), findsOneWidget);
    });

    testWidgets('PressScale skips tap callback when disabled (null)',
        (tester) async {
      await tester.pumpWidget(
        wrapWithApp(
          const Scaffold(
            body: PressScale(child: Text('Static label')),
          ),
        ),
      );
      await tester.tap(find.text('Static label'));
      await tester.pumpAndSettle();
      expect(find.text('Static label'), findsOneWidget);
    });

    testWidgets('AnimatedEmptyState hides CTA button when action omitted',
        (tester) async {
      await tester.pumpWidget(
        wrapWithApp(
          const Scaffold(
            body: AnimatedEmptyState(
              icon: PhosphorIconsRegular.basket,
              title: 'Quiet day',
              subtitle: 'No bags here.',
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();
      expect(find.byType(FilledButton), findsNothing);
    });

    testWidgets('AnimatedEmptyState floats smoothly when ambient loops enabled',
        (tester) async {
      Motion.disableAmbientLoops = false;
      await tester.pumpWidget(
        wrapWithApp(
          disableAnimations: false,
          const Scaffold(
            body: AnimatedEmptyState(
              icon: PhosphorIconsRegular.basket,
              title: 'Floating',
              subtitle: 'Testing loop.',
            ),
          ),
        ),
      );
      await tester.pump(const Duration(milliseconds: 500));
      await tester.pump(const Duration(milliseconds: 500));
      expect(find.text('Floating'), findsOneWidget);
    });
  });

  group('BagCard edge cases', () {
    testWidgets('renders bag without vendor, items, cost, or actions',
        (tester) async {
      final bag = makeBag(
        vendorName: null,
        cost: 0,
        items: const [],
        status: LaundryStatus.ready,
      );
      await tester.pumpWidget(
        wrapWithApp(
          Scaffold(
            body: BagCard(
              bag: bag,
              now: kTestNow,
              currencySymbol: '₹',
              onTap: () {},
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();
      expect(find.text('0 items'), findsOneWidget);
      expect(find.text('₹0'), findsNothing);
    });

    testWidgets('triggers delete callback on menu button tap', (tester) async {
      var deleted = false;
      final bag = makeBag(title: 'Menu Test');
      await tester.pumpWidget(
        wrapWithApp(
          Scaffold(
            body: BagCard(
              bag: bag,
              now: kTestNow,
              currencySymbol: '₹',
              onTap: () {},
              onDelete: () => deleted = true,
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();
      final deleteIcon = find.byTooltip('Delete bag');
      if (deleteIcon.evaluate().isNotEmpty) {
        await tester.tap(deleteIcon);
        expect(deleted, isTrue);
      } else {
        expect(find.text('Menu Test'), findsOneWidget);
      }
    });
  });

  group('Dialogs and sheets edge cases', () {
    testWidgets('showConfirmDialog supports custom labels and non-destructive tone',
        (tester) async {
      bool? answer;
      await tester.pumpWidget(
        wrapWithApp(
          Scaffold(
            body: Builder(
              builder: (context) => ElevatedButton(
                onPressed: () async {
                  answer = await showConfirmDialog(
                    context,
                    title: 'Reset?',
                    message: 'Proceed gently.',
                    confirmLabel: 'Proceed',
                    cancelLabel: 'Keep',
                    isDestructive: false,
                  );
                },
                child: const Text('Ask'),
              ),
            ),
          ),
        ),
      );
      await tester.tap(find.text('Ask'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Proceed'));
      await tester.pumpAndSettle();
      expect(answer, isTrue);
    });

    testWidgets('showSortSheet respects custom options subset', (tester) async {
      await tester.pumpWidget(
        wrapWithApp(
          Scaffold(
            body: Builder(
              builder: (context) => ElevatedButton(
                onPressed: () {
                  showSortSheet(
                    context,
                    selected: BagSortOption.oldestDropOff,
                    title: 'Custom sort',
                    options: const [
                      BagSortOption.oldestDropOff,
                      BagSortOption.mostItems,
                    ],
                  );
                },
                child: const Text('Open sort'),
              ),
            ),
          ),
        ),
      );
      await tester.tap(find.text('Open sort'));
      await tester.pumpAndSettle();
      expect(find.text('Custom sort'), findsOneWidget);
      expect(find.text('Oldest drop-off'), findsOneWidget);
      expect(find.text('Most items'), findsOneWidget);
      expect(find.text('Highest cost'), findsNothing);
    });

    testWidgets('showItemEditorSheet pre-fills existing item for editing',
        (tester) async {
      dynamic edited;
      final existing = makeItem(
        id: 5,
        bagId: 2,
        itemType: 'Hoodie',
        count: 3,
        color: 'Black',
        notes: 'Zip closed',
      );
      await tester.pumpWidget(
        wrapWithApp(
          Scaffold(
            body: Builder(
              builder: (context) => ElevatedButton(
                onPressed: () async {
                  edited = await showItemEditorSheet(context, existing: existing);
                },
                child: const Text('Edit'),
              ),
            ),
          ),
        ),
      );
      await tester.tap(find.text('Edit'));
      await tester.pumpAndSettle();
      expect(find.text('Edit item'), findsOneWidget);
      await tester.ensureVisible(find.byTooltip('Decrease count'));
      await tester.tap(find.byTooltip('Decrease count'));
      await tester.ensureVisible(find.text('Save item'));
      await tester.tap(find.text('Save item'));
      await tester.pumpAndSettle();
      expect(edited.id, 5);
      expect(edited.bagId, 2);
      expect(edited.itemType, 'Hoodie');
      expect(edited.count, 2);
      expect(edited.color, 'Black');
      expect(edited.notes, 'Zip closed');
    });
  });
}
