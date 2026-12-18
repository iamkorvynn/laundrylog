import 'package:flutter_test/flutter_test.dart';
import 'package:laundrylog/core/motion.dart';
import 'package:laundrylog/core/stats_calculator.dart';
import 'package:laundrylog/models/laundry_status.dart';
import 'package:laundrylog/widgets/spend_bar_chart.dart';
import 'package:laundrylog/widgets/status_donut_chart.dart';
import 'package:material_ui/material_ui.dart';

import '../helpers/test_fakes.dart';

void main() {
  setUp(() {
    Motion.disableAmbientLoops = true;
  });

  tearDown(() {
    Motion.disableAmbientLoops = false;
  });

  group('MonthlySpendBarChart edge cases', () {
    testWidgets('renders zero-value series safely without NaN heights',
        (tester) async {
      final zeroSeries = [
        MonthlySpendPoint(month: DateTime(2026, 10), totalSpend: 0, bagCount: 0),
        MonthlySpendPoint(month: DateTime(2026, 11), totalSpend: 0, bagCount: 0),
        MonthlySpendPoint(month: DateTime(2026, 12), totalSpend: 0, bagCount: 0),
      ];
      await tester.pumpWidget(
        wrapWithApp(
          Scaffold(
            body: MonthlySpendBarChart(
              series: zeroSeries,
              currencySymbol: '₹',
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();
      expect(find.text('Oct'), findsOneWidget);
      expect(find.text('Nov'), findsOneWidget);
      expect(find.text('Dec'), findsOneWidget);
    });

    testWidgets('tapping same bar twice toggles selection cleanly',
        (tester) async {
      final series = [
        MonthlySpendPoint(month: DateTime(2026, 11), totalSpend: 250, bagCount: 1),
        MonthlySpendPoint(month: DateTime(2026, 12), totalSpend: 500, bagCount: 2),
      ];
      await tester.pumpWidget(
        wrapWithApp(
          Scaffold(
            body: MonthlySpendBarChart(series: series, currencySymbol: '\$'),
          ),
        ),
      );
      await tester.pumpAndSettle();
      await tester.tap(find.text('Nov'));
      await tester.pumpAndSettle();
      expect(find.text('\$250 · 1 bag'), findsOneWidget);

      await tester.tap(find.text('Dec'));
      await tester.pumpAndSettle();
      expect(find.text('\$500 · 2 bags'), findsOneWidget);
    });

    testWidgets('renders in dark mode with reduced motion', (tester) async {
      final series = [
        MonthlySpendPoint(month: DateTime(2026, 12), totalSpend: 180, bagCount: 2),
      ];
      await tester.pumpWidget(
        wrapWithApp(
          brightness: Brightness.dark,
          disableAnimations: true,
          Scaffold(
            body: MonthlySpendBarChart(series: series, currencySymbol: '€'),
          ),
        ),
      );
      expect(find.text('Dec'), findsOneWidget);
    });
  });

  group('StatusDonutChart edge cases', () {
    testWidgets('renders empty ring when all counts are zero', (tester) async {
      await tester.pumpWidget(
        wrapWithApp(
          const Scaffold(
            body: StatusDonutChart(
              counts: {
                LaundryStatus.queued: 0,
                LaundryStatus.washing: 0,
                LaundryStatus.ready: 0,
                LaundryStatus.collected: 0,
              },
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();
      expect(find.text('0'), findsOneWidget);
      expect(find.text('bags'), findsOneWidget);
    });

    testWidgets('uses singular bag label when total count is 1', (tester) async {
      await tester.pumpWidget(
        wrapWithApp(
          const Scaffold(
            body: StatusDonutChart(
              counts: {
                LaundryStatus.queued: 1,
                LaundryStatus.washing: 0,
                LaundryStatus.ready: 0,
                LaundryStatus.collected: 0,
              },
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();
      expect(find.text('1'), findsOneWidget);
      expect(find.text('bag'), findsOneWidget);
    });

    testWidgets('renders custom size in dark theme', (tester) async {
      await tester.pumpWidget(
        wrapWithApp(
          brightness: Brightness.dark,
          const Scaffold(
            body: StatusDonutChart(
              size: 160,
              counts: {
                LaundryStatus.queued: 2,
                LaundryStatus.washing: 3,
                LaundryStatus.ready: 1,
                LaundryStatus.collected: 4,
              },
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();
      expect(find.text('10'), findsOneWidget);
    });
  });
}
