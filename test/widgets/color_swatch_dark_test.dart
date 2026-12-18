import 'package:flutter_test/flutter_test.dart';
import 'package:laundrylog/core/motion.dart';
import 'package:laundrylog/widgets/color_swatch.dart';
import 'package:material_ui/material_ui.dart';

import '../helpers/test_fakes.dart';

void main() {
  setUp(() => Motion.disableAmbientLoops = true);
  tearDown(() => Motion.disableAmbientLoops = false);

  testWidgets('ColorSwatchDot labels blank color name as Unknown colour',
      (tester) async {
    final handle = tester.ensureSemantics();
    await tester.pumpWidget(
      wrapWithApp(const Scaffold(body: ColorSwatchDot(colorName: '  '))),
    );
    expect(find.bySemanticsLabel('Unknown colour'), findsOneWidget);
    handle.dispose();
  });

  testWidgets('ColorSwatchRow renders light swatches cleanly in dark mode',
      (tester) async {
    await tester.pumpWidget(
      wrapWithApp(
        brightness: Brightness.dark,
        const Scaffold(
          body: ColorSwatchRow(colorNames: ['White', 'Cream', 'Beige']),
        ),
      ),
    );
    expect(find.byType(ColorSwatchDot), findsNWidgets(3));
  });
}
