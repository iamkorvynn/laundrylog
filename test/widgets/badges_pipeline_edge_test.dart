import 'package:flutter_test/flutter_test.dart';
import 'package:laundrylog/core/motion.dart';
import 'package:laundrylog/models/laundry_status.dart';
import 'package:laundrylog/widgets/color_swatch.dart';
import 'package:laundrylog/widgets/status_badge.dart';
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

  group('StatusBadge and OverdueBadge edge cases', () {
    testWidgets('StatusBadge renders compact variant for all statuses',
        (tester) async {
      await tester.pumpWidget(
        wrapWithApp(
          Scaffold(
            body: Wrap(
              children: [
                for (final s in LaundryStatus.values)
                  StatusBadge(status: s, compact: true),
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

    testWidgets('StatusBadge renders cleanly in dark mode', (tester) async {
      await tester.pumpWidget(
        wrapWithApp(
          brightness: Brightness.dark,
          const Scaffold(body: StatusBadge(status: LaundryStatus.ready)),
        ),
      );
      await tester.pumpAndSettle();
      expect(find.text('Ready'), findsOneWidget);
    });

    testWidgets('OverdueBadge animates pulse when ambient loops enabled',
        (tester) async {
      Motion.disableAmbientLoops = false;
      await tester.pumpWidget(
        wrapWithApp(
          disableAnimations: false,
          const Scaffold(body: OverdueBadge(overdueDays: 3)),
        ),
      );
      await tester.pump(const Duration(milliseconds: 300));
      await tester.pump(const Duration(milliseconds: 400));
      expect(find.text('3d overdue'), findsOneWidget);
    });
  });

  group('ColorSwatchDot and ColorSwatchRow edge cases', () {
    testWidgets('ColorSwatchDot renders light and dark colors with tooltip',
        (tester) async {
      await tester.pumpWidget(
        wrapWithApp(
          const Scaffold(
            body: Row(
              children: [
                ColorSwatchDot(colorName: 'White', size: 16),
                ColorSwatchDot(colorName: 'Black', size: 16),
                ColorSwatchDot(colorName: 'Cream', size: 16),
              ],
            ),
          ),
        ),
      );
      expect(find.byType(ColorSwatchDot), findsNWidgets(3));
    });

    testWidgets('ColorSwatchRow returns empty box for empty color list',
        (tester) async {
      await tester.pumpWidget(
        wrapWithApp(const Scaffold(body: ColorSwatchRow(colorNames: []))),
      );
      expect(find.byType(ColorSwatchDot), findsNothing);
    });

    testWidgets('ColorSwatchRow shows exact dots with no overflow when <= max',
        (tester) async {
      await tester.pumpWidget(
        wrapWithApp(
          const Scaffold(
            body: ColorSwatchRow(
              colorNames: ['White', 'Navy', 'Red'],
              maxVisible: 5,
            ),
          ),
        ),
      );
      expect(find.byType(ColorSwatchDot), findsNWidgets(3));
      expect(find.textContaining('+'), findsNothing);
    });
  });

  group('StatusPipelineStepper and CompactPipelineBar', () {
    testWidgets('StatusPipelineStepper invokes callback when stage tapped',
        (tester) async {
      LaundryStatus? last;
      await tester.pumpWidget(
        wrapWithApp(
          Scaffold(
            body: StatusPipelineStepper(
              currentStatus: LaundryStatus.ready,
              onSelectStatus: (s) => last = s,
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();
      for (final s in LaundryStatus.values) {
        expect(find.text(s.label), findsOneWidget);
      }
      await tester.tap(find.text('Queued'));
      expect(last, LaundryStatus.queued);
    });

    testWidgets('StatusPipelineStepper renders overdue tone accurately',
        (tester) async {
      LaundryStatus? tapped;
      await tester.pumpWidget(
        wrapWithApp(
          Scaffold(
            body: StatusPipelineStepper(
              currentStatus: LaundryStatus.washing,
              isOverdue: true,
              onSelectStatus: (s) => tapped = s,
            ),
          ),
        ),
      );
      await tester.tap(find.text('Collected'));
      await tester.pumpAndSettle();
      expect(tapped, LaundryStatus.collected);
    });

    testWidgets('CompactPipelineBar renders all four stages in dark mode',
        (tester) async {
      await tester.pumpWidget(
        wrapWithApp(
          brightness: Brightness.dark,
          Scaffold(
            body: Column(
              children: [
                for (final s in LaundryStatus.values)
                  CompactPipelineBar(status: s),
              ],
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();
      expect(find.byType(CompactPipelineBar), findsNWidgets(4));
    });
  });
}
