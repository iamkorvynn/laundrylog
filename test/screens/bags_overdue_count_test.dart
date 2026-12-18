import 'package:flutter_test/flutter_test.dart';
import 'package:laundrylog/core/motion.dart';
import 'package:laundrylog/models/laundry_status.dart';
import 'package:material_ui/material_ui.dart';

import '../helpers/test_fakes.dart';

void main() {
  setUp(() => Motion.disableAmbientLoops = true);
  tearDown(() => Motion.disableAmbientLoops = false);

  testWidgets('BagsScreen counts multiple overdue bags accurately on filter chip',
      (tester) async {
    tester.view.physicalSize = const Size(430, 932);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await pumpLaundryApp(
      tester,
      bags: [
        makeBag(
          id: 1,
          bagCode: 'O1',
          expectedReturnDate: DateTime(2026, 12, 10),
          status: LaundryStatus.queued,
        ),
        makeBag(
          id: 2,
          bagCode: 'O2',
          expectedReturnDate: DateTime(2026, 12, 12),
          status: LaundryStatus.washing,
        ),
      ],
    );
    await tester.dragUntilVisible(
      find.text('Overdue (2)'),
      find.byType(ListView).first,
      const Offset(-160, 0),
    );
    await tester.pumpAndSettle();
    expect(find.text('Overdue (2)'), findsOneWidget);
  });
}
