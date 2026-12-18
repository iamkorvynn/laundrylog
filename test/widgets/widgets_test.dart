import 'package:flutter_test/flutter_test.dart';
import 'package:laundrylog/core/bag_filter.dart';
import 'package:laundrylog/core/motion.dart';
import 'package:laundrylog/core/phosphor_icons.dart';
import 'package:laundrylog/core/stats_calculator.dart';
import 'package:laundrylog/models/laundry_status.dart';
import 'package:laundrylog/widgets/animated_counters.dart';
import 'package:laundrylog/widgets/bag_card.dart';
import 'package:laundrylog/widgets/color_swatch.dart';
import 'package:laundrylog/widgets/confirm_dialog.dart';
import 'package:laundrylog/widgets/empty_state.dart';
import 'package:laundrylog/widgets/feedback_banner.dart';
import 'package:laundrylog/widgets/item_editor_sheet.dart';
import 'package:laundrylog/widgets/press_scale.dart';
import 'package:laundrylog/widgets/skeleton_shimmer.dart';
import 'package:laundrylog/widgets/sort_sheet.dart';
import 'package:laundrylog/widgets/spend_bar_chart.dart';
import 'package:laundrylog/widgets/status_badge.dart';
import 'package:laundrylog/widgets/status_donut_chart.dart';
import 'package:laundrylog/widgets/status_pipeline.dart';
import 'package:material_ui/material_ui.dart';

import '../helpers/test_fakes.dart';

void main() {
  setUp(() {
    Motion.disableAmbientLoops = true;
  });

  tearDown(() {
    Motion.disableAmbientLoops = false;
  });

  group('Animated counters and progress bar', () {
    testWidgets('AnimatedIntCounter settles on target value', (tester) async {
      await tester.pumpWidget(
        wrapWithApp(
          const Scaffold(body: AnimatedIntCounter(value: 14, suffix: ' bags')),
        ),
      );
      await tester.pumpAndSettle();
      expect(find.text('14 bags'), findsOneWidget);
    });

    testWidgets('AnimatedCurrencyCounter settles on formatted value',
        (tester) async {
      await tester.pumpWidget(
        wrapWithApp(
          const Scaffold(
            body: AnimatedCurrencyCounter(value: 450, symbol: '₹'),
          ),
        ),
      );
      await tester.pumpAndSettle();
      expect(find.text('₹450'), findsOneWidget);
    });

    testWidgets('AnimatedDecimalCounter handles null and numeric values',
        (tester) async {
      await tester.pumpWidget(
        wrapWithApp(
          const Scaffold(
            body: Column(
              children: [
                AnimatedDecimalCounter(value: null),
                AnimatedDecimalCounter(value: 2.5, suffix: 'd'),
              ],
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();
      expect(find.text('—'), findsOneWidget);
      expect(find.text('2.5d'), findsOneWidget);
    });

    testWidgets('AnimatedProgressBar clamps bounds safely', (tester) async {
      await tester.pumpWidget(
        wrapWithApp(
          const Scaffold(
            body: Column(
              children: [
                AnimatedProgressBar(value: -0.5, color: Colors.teal),
                AnimatedProgressBar(value: 1.5, color: Colors.teal),
              ],
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();
      expect(find.byType(AnimatedProgressBar), findsNWidgets(2));
    });
  });

  group('Badges, swatches, and pipeline widgets', () {
    testWidgets('StatusBadge renders every pipeline status', (tester) async {
      await tester.pumpWidget(
        wrapWithApp(
          Scaffold(
            body: Column(
              children: [
                for (final s in LaundryStatus.values) StatusBadge(status: s),
              ],
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();
      for (final s in LaundryStatus.values) {
        expect(find.text(s.label), findsOneWidget);
      }
    });

    testWidgets('OverdueBadge renders singular and plural overdue days',
        (tester) async {
      await tester.pumpWidget(
        wrapWithApp(
          const Scaffold(
            body: Column(
              children: [
                OverdueBadge(overdueDays: 1),
                OverdueBadge(overdueDays: 4),
              ],
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();
      expect(find.text('1d overdue'), findsOneWidget);
      expect(find.text('4d overdue'), findsOneWidget);
    });

    testWidgets('ColorSwatchRow truncates with overflow count', (tester) async {
      await tester.pumpWidget(
        wrapWithApp(
          const Scaffold(
            body: ColorSwatchRow(
              colorNames: ['White', 'Black', 'Navy', 'Blue', 'Red', 'Green'],
              maxVisible: 4,
            ),
          ),
        ),
      );
      expect(find.text('+2'), findsOneWidget);
      expect(find.byType(ColorSwatchDot), findsNWidgets(4));
    });

    testWidgets('StatusPipelineStepper fires callback on stage tap',
        (tester) async {
      LaundryStatus? selected;
      await tester.pumpWidget(
        wrapWithApp(
          Scaffold(
            body: StatusPipelineStepper(
              currentStatus: LaundryStatus.queued,
              onSelectStatus: (s) => selected = s,
            ),
          ),
        ),
      );
      await tester.tap(find.text('Ready'));
      await tester.pumpAndSettle();
      expect(selected, LaundryStatus.ready);
    });

    testWidgets('CompactPipelineBar renders for overdue and normal bags',
        (tester) async {
      await tester.pumpWidget(
        wrapWithApp(
          const Scaffold(
            body: Column(
              children: [
                CompactPipelineBar(status: LaundryStatus.washing),
                CompactPipelineBar(
                  status: LaundryStatus.ready,
                  isOverdue: true,
                ),
              ],
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();
      expect(find.byType(CompactPipelineBar), findsNWidgets(2));
    });
  });

  group('Empty state, shimmer, press scale, and shake', () {
    testWidgets('AnimatedEmptyState triggers action CTA', (tester) async {
      var tapped = false;
      await tester.pumpWidget(
        wrapWithApp(
          Scaffold(
            body: AnimatedEmptyState(
              icon: PhosphorIconsRegular.basket,
              title: 'Nothing here',
              subtitle: 'Add a bag to begin.',
              actionLabel: 'Add now',
              onAction: () => tapped = true,
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();
      await tester.tap(find.text('Add now'));
      expect(tapped, isTrue);
    });

    testWidgets('SkeletonShimmerList settles cleanly with loops disabled',
        (tester) async {
      await tester.pumpWidget(
        wrapWithApp(const Scaffold(body: SkeletonShimmerList(itemCount: 3))),
      );
      await tester.pumpAndSettle();
      expect(find.byType(Card), findsNWidgets(3));
    });

    testWidgets('SkeletonShimmerList animates smoothly when loops enabled',
        (tester) async {
      Motion.disableAmbientLoops = false;
      await tester.pumpWidget(
        wrapWithApp(
          const Scaffold(body: SkeletonShimmerList(itemCount: 2)),
          disableAnimations: false,
        ),
      );
      await tester.pump(const Duration(milliseconds: 250));
      await tester.pump(const Duration(milliseconds: 250));
      expect(find.byType(ShaderMask), findsNWidgets(2));
    });

    testWidgets('PressScale triggers tap callback', (tester) async {
      var count = 0;
      await tester.pumpWidget(
        wrapWithApp(
          Scaffold(
            body: PressScale(
              onTap: () => count++,
              child: const Text('Press me'),
            ),
          ),
        ),
      );
      await tester.tap(find.text('Press me'));
      await tester.pumpAndSettle();
      expect(count, 1);
    });

    testWidgets('ShakeOnTrigger runs finite shake without hanging',
        (tester) async {
      await tester.pumpWidget(
        wrapWithApp(
          const Scaffold(
            body: ShakeOnTrigger(triggerCount: 0, child: Text('Submit')),
          ),
        ),
      );
      await tester.pumpWidget(
        wrapWithApp(
          const Scaffold(
            body: ShakeOnTrigger(triggerCount: 1, child: Text('Submit')),
          ),
        ),
      );
      await tester.pumpAndSettle();
      expect(find.text('Submit'), findsOneWidget);
    });
  });

  group('BagCard', () {
    testWidgets('shows overdue badge, cost, items, and quick advance',
        (tester) async {
      var advanced = false;
      var opened = false;
      final bag = makeBag(
        bagCode: 'BAG-042',
        title: 'Hostel Cottons',
        vendorName: 'Campus Wash',
        expectedReturnDate: DateTime(2026, 12, 16), // 2d overdue
        status: LaundryStatus.washing,
        cost: 160,
        items: [
          makeItem(itemType: 'Shirt', count: 3, color: 'White'),
          makeItem(itemType: 'Jeans', count: 2, color: 'Navy'),
        ],
      );

      await tester.pumpWidget(
        wrapWithApp(
          Scaffold(
            body: BagCard(
              bag: bag,
              now: kTestNow,
              currencySymbol: '₹',
              onTap: () => opened = true,
              onAdvanceStatus: () => advanced = true,
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();
      expect(find.text('BAG-042'), findsOneWidget);
      expect(find.text('Hostel Cottons'), findsOneWidget);
      expect(find.text('Campus Wash'), findsOneWidget);
      expect(find.text('5 items'), findsOneWidget);
      expect(find.text('2d overdue'), findsOneWidget);
      expect(find.text('₹160'), findsOneWidget);

      await tester.tap(find.text('Mark Ready'));
      expect(advanced, isTrue);

      await tester.tap(find.text('Hostel Cottons'));
      expect(opened, isTrue);
    });

    testWidgets('shows Re-wash action for collected bags', (tester) async {
      var duplicated = false;
      final bag = makeBag(
        status: LaundryStatus.collected,
        collectedDate: DateTime(2026, 12, 17),
      );
      await tester.pumpWidget(
        wrapWithApp(
          Scaffold(
            body: BagCard(
              bag: bag,
              now: kTestNow,
              currencySymbol: '₹',
              onTap: () {},
              onDuplicate: () => duplicated = true,
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();
      await tester.tap(find.text('Re-wash'));
      expect(duplicated, isTrue);
    });
  });

  group('Charts', () {
    testWidgets('MonthlySpendBarChart selects bar on tap', (tester) async {
      final series = [
        MonthlySpendPoint(
          month: DateTime(2026, 10),
          totalSpend: 150,
          bagCount: 2,
        ),
        MonthlySpendPoint(
          month: DateTime(2026, 11),
          totalSpend: 300,
          bagCount: 3,
        ),
        MonthlySpendPoint(
          month: DateTime(2026, 12),
          totalSpend: 200,
          bagCount: 2,
        ),
      ];
      await tester.pumpWidget(
        wrapWithApp(
          Scaffold(
            body: Padding(
              padding: const EdgeInsets.all(16),
              child: MonthlySpendBarChart(
                series: series,
                currencySymbol: '₹',
              ),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();
      expect(find.text('Tap a bar for monthly breakdown'), findsOneWidget);
      await tester.tap(find.text('Nov'));
      await tester.pumpAndSettle();
      expect(find.text('November 2026'), findsOneWidget);
      expect(find.text('₹300 · 3 bags'), findsOneWidget);
    });

    testWidgets('StatusDonutChart displays total bag count', (tester) async {
      await tester.pumpWidget(
        wrapWithApp(
          const Scaffold(
            body: StatusDonutChart(
              counts: {
                LaundryStatus.queued: 1,
                LaundryStatus.washing: 2,
                LaundryStatus.ready: 1,
                LaundryStatus.collected: 3,
              },
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();
      expect(find.text('7'), findsOneWidget);
      expect(find.text('bags'), findsOneWidget);
    });
  });

  group('Dialogs and sheets', () {
    testWidgets('showConfirmDialog returns true on confirm and false on cancel',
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
                    title: 'Delete bag?',
                    message: 'Confirm removal.',
                  );
                },
                child: const Text('Open'),
              ),
            ),
          ),
        ),
      );
      await tester.tap(find.text('Open'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Delete'));
      await tester.pumpAndSettle();
      expect(answer, isTrue);

      await tester.tap(find.text('Open'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Cancel'));
      await tester.pumpAndSettle();
      expect(answer, isFalse);
    });

    testWidgets('showSortSheet returns selected sort option', (tester) async {
      BagSortOption? chosen;
      await tester.pumpWidget(
        wrapWithApp(
          Scaffold(
            body: Builder(
              builder: (context) => ElevatedButton(
                onPressed: () async {
                  chosen = await showSortSheet(
                    context,
                    selected: BagSortOption.newestDropOff,
                  );
                },
                child: const Text('Sort'),
              ),
            ),
          ),
        ),
      );
      await tester.tap(find.text('Sort'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Highest cost'));
      await tester.pumpAndSettle();
      expect(chosen, BagSortOption.highestCost);
    });

    testWidgets('showItemEditorSheet adds item with stepper and swatch',
        (tester) async {
      dynamic result;
      await tester.pumpWidget(
        wrapWithApp(
          Scaffold(
            body: Builder(
              builder: (context) => ElevatedButton(
                onPressed: () async {
                  result = await showItemEditorSheet(context);
                },
                child: const Text('Add item'),
              ),
            ),
          ),
        ),
      );
      await tester.tap(find.text('Add item'));
      await tester.pumpAndSettle();
      await tester.ensureVisible(find.text('Jeans'));
      await tester.tap(find.text('Jeans'));
      await tester.ensureVisible(find.byTooltip('Increase count'));
      await tester.tap(find.byTooltip('Increase count'));
      await tester.tap(find.byTooltip('Increase count'));
      await tester.ensureVisible(find.text('Navy'));
      await tester.tap(find.text('Navy'));
      await tester.pumpAndSettle();
      await tester.ensureVisible(find.text('Add to bag'));
      await tester.tap(find.text('Add to bag'));
      await tester.pumpAndSettle();
      expect(result.itemType, 'Jeans');
      expect(result.count, 3);
      expect(result.color, 'Navy');
    });
  });
}
