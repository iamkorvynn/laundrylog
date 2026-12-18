import 'package:flutter_test/flutter_test.dart';
import 'package:laundrylog/core/motion.dart';
import 'package:laundrylog/models/app_settings.dart';
import 'package:laundrylog/models/laundry_status.dart';
import 'package:material_ui/material_ui.dart';

import '../helpers/test_fakes.dart';

void main() {
  setUp(() {
    Motion.disableAmbientLoops = true;
  });

  tearDown(() {
    Motion.disableAmbientLoops = false;
  });

  group('Theme mode and accent palette sweeps', () {
    for (final palette in AccentPalette.all) {
      testWidgets('renders AppShell cleanly with ${palette.label} light theme',
          (tester) async {
        await pumpLaundryApp(
          tester,
          settings: AppSettings(
            onboardingCompleted: true,
            themeMode: ThemeMode.light,
            accentKey: palette.key,
          ),
          bags: [makeBag(id: 1, title: '${palette.label} Bag')],
        );
        expect(find.text('${palette.label} Bag'), findsOneWidget);
      });

      testWidgets('renders AppShell cleanly with ${palette.label} dark theme',
          (tester) async {
        await pumpLaundryApp(
          tester,
          settings: AppSettings(
            onboardingCompleted: true,
            themeMode: ThemeMode.dark,
            accentKey: palette.key,
          ),
          bags: [
            makeBag(
              id: 1,
              title: '${palette.label} Dark',
              status: LaundryStatus.washing,
              expectedReturnDate: DateTime(2026, 12, 16),
            ),
          ],
        );
        expect(find.text('${palette.label} Dark'), findsOneWidget);
      });
    }

    for (final currency in CurrencyOption.all) {
      testWidgets('formats dashboard spend using ${currency.code}',
          (tester) async {
        await pumpLaundryApp(
          tester,
          settings: AppSettings(
            onboardingCompleted: true,
            currencySymbol: currency.symbol,
          ),
          bags: [
            makeBag(
              id: 1,
              dropOffDate: DateTime(2026, 12, 12),
              cost: 250,
            ),
          ],
        );
        expect(find.text('${currency.symbol}250'), findsWidgets);
      });
    }
  });
}
