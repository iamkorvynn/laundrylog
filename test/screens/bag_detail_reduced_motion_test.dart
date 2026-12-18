import 'package:flutter_test/flutter_test.dart';
import 'package:laundrylog/core/motion.dart';
import 'package:laundrylog/models/laundry_status.dart';
import 'package:laundrylog/screens/bag_detail_screen.dart';

import '../helpers/test_fakes.dart';

void main() {
  setUp(() => Motion.disableAmbientLoops = true);
  tearDown(() => Motion.disableAmbientLoops = false);

  testWidgets('BagDetailScreen skips entrance animations under reduced motion',
      (tester) async {
    final ctrl = await pumpLaundryApp(
      tester,
      bags: [
        makeBag(
          id: 1,
          title: 'Reduced Detail',
          expectedReturnDate: DateTime(2026, 12, 15),
          status: LaundryStatus.queued,
        ),
      ],
    );
    await tester.pumpWidget(
      wrapWithApp(
        disableAnimations: true,
        BagDetailScreen(controller: ctrl, bagId: 1),
      ),
    );
    expect(find.text('Reduced Detail'), findsOneWidget);
    expect(find.textContaining('3 days overdue'), findsOneWidget);
  });
}
