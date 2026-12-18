import 'package:flutter_test/flutter_test.dart';
import 'package:laundrylog/core/motion.dart';
import 'package:laundrylog/widgets/bag_card.dart';
import 'package:laundrylog/models/laundry_status.dart';
import 'package:material_ui/material_ui.dart';

import '../helpers/test_fakes.dart';

void main() {
  setUp(() => Motion.disableAmbientLoops = true);
  tearDown(() => Motion.disableAmbientLoops = false);

  testWidgets('BagCard hides reminder bell icon for collected bags', (tester) async {
    final bag = makeBag(
      status: LaundryStatus.collected,
      reminderEnabled: true,
      collectedDate: DateTime(2026, 12, 18),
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
    expect(find.text('Collected 18 Dec'), findsOneWidget);
  });
}
