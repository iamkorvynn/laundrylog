import 'package:flutter_test/flutter_test.dart';
import 'package:laundrylog/core/motion.dart';
import 'package:laundrylog/models/laundry_status.dart';
import 'package:material_ui/material_ui.dart';

import '../helpers/test_fakes.dart';

void main() {
  setUp(() => Motion.disableAmbientLoops = true);
  tearDown(() => Motion.disableAmbientLoops = false);

  testWidgets('HistoryScreen month header exposes semantic header label',
      (tester) async {
    final handle = tester.ensureSemantics();
    await pumpLaundryApp(
      tester,
      bags: [
        makeBag(
          id: 1,
          status: LaundryStatus.collected,
          collectedDate: DateTime(2026, 12, 10),
          cost: 150,
        ),
      ],
    );
    await tester.tap(
      find.descendant(
        of: find.byType(NavigationBar),
        matching: find.text('History'),
      ),
    );
    await tester.pumpAndSettle();
    expect(
      find.bySemanticsLabel(RegExp('December 2026, 1 bag, total ₹150')),
      findsOneWidget,
    );
    handle.dispose();
  });
}
