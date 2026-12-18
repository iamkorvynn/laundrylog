import 'package:flutter_test/flutter_test.dart';
import 'package:laundrylog/core/motion.dart';
import 'package:laundrylog/models/laundry_status.dart';
import 'package:laundrylog/widgets/bag_card.dart';
import 'package:material_ui/material_ui.dart';

import '../helpers/test_fakes.dart';

void main() {
  setUp(() => Motion.disableAmbientLoops = true);
  tearDown(() => Motion.disableAmbientLoops = false);

  testWidgets('BagCard renders overdue card cleanly in dark mode', (tester) async {
    final bag = makeBag(
      bagCode: 'DRK-1',
      title: 'Dark Overdue',
      status: LaundryStatus.queued,
      expectedReturnDate: DateTime(2026, 12, 14),
      cost: 240,
    );
    await tester.pumpWidget(
      wrapWithApp(
        brightness: Brightness.dark,
        Scaffold(
          body: BagCard(
            bag: bag,
            now: kTestNow,
            currencySymbol: '₹',
            onTap: () {},
            onAdvanceStatus: () {},
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.text('4d overdue'), findsOneWidget);
    expect(find.text('Start Washing'), findsOneWidget);
  });

  testWidgets('BagCard truncates extremely long title and vendor safely',
      (tester) async {
    final bag = makeBag(
      title: 'Extremely Long Hostel Laundry Bag Title For Winter Blankets',
      vendorName: 'Super Duper Express Campus Hostel Dhobi Services',
      bagCode: 'LONG-TAG-9999',
    );
    await tester.pumpWidget(
      wrapWithApp(
        Scaffold(
          body: SizedBox(
            width: 300,
            child: BagCard(
              bag: bag,
              now: kTestNow,
              currencySymbol: '₹',
              onTap: () {},
            ),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.byType(BagCard), findsOneWidget);
  });
}
