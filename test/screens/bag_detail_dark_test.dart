import 'package:flutter_test/flutter_test.dart';
import 'package:laundrylog/core/motion.dart';
import 'package:laundrylog/screens/bag_detail_screen.dart';
import 'package:material_ui/material_ui.dart';

import '../helpers/test_fakes.dart';

void main() {
  setUp(() => Motion.disableAmbientLoops = true);
  tearDown(() => Motion.disableAmbientLoops = false);

  testWidgets('BagDetailScreen renders cleanly in dark mode', (tester) async {
    final ctrl = await pumpLaundryApp(
      tester,
      bags: [makeBag(id: 1, bagCode: 'DET-1', title: 'Dark Detail')],
    );
    await tester.pumpWidget(
      wrapWithApp(
        brightness: Brightness.dark,
        BagDetailScreen(controller: ctrl, bagId: 1),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.text('DET-1'), findsOneWidget);
    expect(find.text('Dark Detail'), findsOneWidget);
  });
}
