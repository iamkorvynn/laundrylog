import 'package:flutter_test/flutter_test.dart';
import 'package:laundrylog/core/motion.dart';
import 'package:laundrylog/core/stats_calculator.dart';
import 'package:laundrylog/models/laundry_status.dart';
import 'package:laundrylog/screens/splash_screen.dart';
import 'package:laundrylog/widgets/bag_card.dart';
import 'package:laundrylog/widgets/color_swatch.dart';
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

  group('Accessibility Semantics coverage', () {
    testWidgets('StatusBadge exposes status semantics label', (tester) async {
      final handle = tester.ensureSemantics();
      await tester.pumpWidget(
        wrapWithApp(const Scaffold(body: StatusBadge(status: LaundryStatus.washing))),
      );
      await tester.pumpAndSettle();
      expect(find.bySemanticsLabel(RegExp('Status: Washing')), findsOneWidget);
      handle.dispose();
    });

    testWidgets('OverdueBadge exposes singular and plural semantics', (tester) async {
      final handle = tester.ensureSemantics();
      await tester.pumpWidget(
        wrapWithApp(
          const Scaffold(
            body: Column(
              children: [
                OverdueBadge(overdueDays: 1),
                OverdueBadge(overdueDays: 5),
              ],
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();
      expect(find.bySemanticsLabel(RegExp('1 day overdue')), findsOneWidget);
      expect(find.bySemanticsLabel(RegExp('5 days overdue')), findsOneWidget);
      handle.dispose();
    });

    testWidgets('ColorSwatchDot exposes colour name semantics', (tester) async {
      final handle = tester.ensureSemantics();
      await tester.pumpWidget(
        wrapWithApp(const Scaffold(body: ColorSwatchDot(colorName: 'Navy'))),
      );
      expect(find.bySemanticsLabel('Navy'), findsOneWidget);
      handle.dispose();
    });

    testWidgets('ColorSwatchRow exposes merged colour list semantics', (tester) async {
      final handle = tester.ensureSemantics();
      await tester.pumpWidget(
        wrapWithApp(
          const Scaffold(
            body: ColorSwatchRow(colorNames: ['White', 'Blue']),
          ),
        ),
      );
      expect(find.bySemanticsLabel('Colours: White, Blue'), findsOneWidget);
      handle.dispose();
    });

    testWidgets('StatusDonutChart exposes total bag count semantics', (tester) async {
      final handle = tester.ensureSemantics();
      await tester.pumpWidget(
        wrapWithApp(
          const Scaffold(
            body: StatusDonutChart(
              counts: {
                LaundryStatus.queued: 2,
                LaundryStatus.washing: 1,
                LaundryStatus.ready: 0,
                LaundryStatus.collected: 0,
              },
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();
      expect(
        find.bySemanticsLabel(RegExp('Pipeline breakdown: 3 total bags')),
        findsOneWidget,
      );
      handle.dispose();
    });

    testWidgets('MonthlySpendBarChart exposes bar button semantics', (tester) async {
      final handle = tester.ensureSemantics();
      await tester.pumpWidget(
        wrapWithApp(
          Scaffold(
            body: MonthlySpendBarChart(
              series: [
                MonthlySpendPoint(
                  month: DateTime(2026, 12),
                  totalSpend: 100,
                  bagCount: 2,
                ),
              ],
              currencySymbol: '₹',
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();
      expect(
        find.bySemanticsLabel(RegExp('December 2026: 2 bags')),
        findsOneWidget,
      );
      handle.dispose();
    });

    testWidgets('StatusPipelineStepper exposes stage semantics', (tester) async {
      final handle = tester.ensureSemantics();
      await tester.pumpWidget(
        wrapWithApp(
          Scaffold(
            body: StatusPipelineStepper(
              currentStatus: LaundryStatus.washing,
              onSelectStatus: (_) {},
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();
      expect(
        find.bySemanticsLabel(RegExp('Queued stage, completed')),
        findsOneWidget,
      );
      expect(
        find.bySemanticsLabel(RegExp('Washing stage, current')),
        findsOneWidget,
      );
      handle.dispose();
    });

    testWidgets('BagCard exposes descriptive container semantics', (tester) async {
      final handle = tester.ensureSemantics();
      await tester.pumpWidget(
        wrapWithApp(
          Scaffold(
            body: BagCard(
              bag: makeBag(
                bagCode: 'BAG-077',
                title: 'Lab Coats',
                status: LaundryStatus.queued,
              ),
              now: kTestNow,
              currencySymbol: '₹',
              onTap: () {},
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();
      expect(
        find.bySemanticsLabel(RegExp('Lab Coats, BAG-077, Queued')),
        findsOneWidget,
      );
      handle.dispose();
    });

    testWidgets('SplashScreen exposes emblem logo semantics', (tester) async {
      final handle = tester.ensureSemantics();
      await tester.pumpWidget(wrapWithApp(const SplashScreen()));
      await tester.pumpAndSettle();
      expect(find.bySemanticsLabel('LaundryLog app logo'), findsOneWidget);
      handle.dispose();
    });
  });
}
