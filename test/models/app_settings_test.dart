import 'package:flutter_test/flutter_test.dart';
import 'package:laundrylog/models/app_settings.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  group('AccentPalette', () {
    test('has 6 curated palettes with unique keys', () {
      expect(AccentPalette.all.length, 6);
      final keys = AccentPalette.all.map((p) => p.key).toSet();
      expect(keys.length, 6);
    });

    test('fromKey finds known palette or falls back to oceanTeal', () {
      expect(AccentPalette.fromKey('indigo_wash'), AccentPalette.indigoWash);
      expect(AccentPalette.fromKey('fresh_sage'), AccentPalette.freshSage);
      expect(
        AccentPalette.fromKey('terracotta_tag'),
        AccentPalette.terracottaTag,
      );
      expect(AccentPalette.fromKey('slate_blue'), AccentPalette.slateBlue);
      expect(AccentPalette.fromKey('plum_rinse'), AccentPalette.plumRinse);
      expect(AccentPalette.fromKey('unknown'), AccentPalette.oceanTeal);
      expect(AccentPalette.fromKey(null), AccentPalette.oceanTeal);
    });
  });

  group('CurrencyOption', () {
    test('supports INR, USD, EUR, and GBP', () {
      expect(CurrencyOption.all.map((c) => c.code), [
        'INR',
        'USD',
        'EUR',
        'GBP',
      ]);
    });

    test('fromSymbol falls back to INR', () {
      expect(CurrencyOption.fromSymbol('\$').code, 'USD');
      expect(CurrencyOption.fromSymbol('€').code, 'EUR');
      expect(CurrencyOption.fromSymbol('£').code, 'GBP');
      expect(CurrencyOption.fromSymbol('¥').code, 'INR');
      expect(CurrencyOption.fromSymbol(null).code, 'INR');
    });
  });

  group('AppSettings', () {
    test('default values are sane for hostel users', () {
      const s = AppSettings();
      expect(s.themeMode, ThemeMode.system);
      expect(s.accentKey, 'ocean_teal');
      expect(s.onboardingCompleted, isFalse);
      expect(s.currencySymbol, '₹');
      expect(s.defaultTurnaroundDays, 2);
      expect(s.defaultVendor, '');
      expect(s.notificationsEnabled, isTrue);
      expect(s.reminderHour, 9);
      expect(s.reminderMinute, 0);
      expect(s.reminderTimeOfDay, const TimeOfDay(hour: 9, minute: 0));
    });

    test('toEntries and fromEntries round-trip all preferences', () {
      const original = AppSettings(
        themeMode: ThemeMode.dark,
        accentKey: 'plum_rinse',
        onboardingCompleted: true,
        currencySymbol: '\$',
        defaultTurnaroundDays: 4,
        defaultVendor: 'Hostel Wash Room',
        notificationsEnabled: false,
        reminderHour: 18,
        reminderMinute: 45,
      );
      final restored = AppSettings.fromEntries(original.toEntries());
      expect(restored, original);
      expect(restored.hashCode, original.hashCode);
    });

    test('fromEntries clamps out-of-range numeric values', () {
      final parsed = AppSettings.fromEntries({
        'theme_mode': 'light',
        'accent_color': 'fresh_sage',
        'default_turnaround_days': '999',
        'reminder_hour': '42',
        'reminder_minute': '-5',
        'currency_symbol': 'invalid',
      });
      expect(parsed.themeMode, ThemeMode.light);
      expect(parsed.accent, AccentPalette.freshSage);
      expect(parsed.defaultTurnaroundDays, 30);
      expect(parsed.reminderHour, 23);
      expect(parsed.reminderMinute, 0);
      expect(parsed.currencySymbol, '₹');
    });

    test('fromEntries handles empty map cleanly', () {
      expect(AppSettings.fromEntries({}), const AppSettings());
    });

    test('copyWith overrides selected fields only', () {
      const s = AppSettings();
      final updated = s.copyWith(
        themeMode: ThemeMode.light,
        onboardingCompleted: true,
      );
      expect(updated.themeMode, ThemeMode.light);
      expect(updated.onboardingCompleted, isTrue);
      expect(updated.accentKey, s.accentKey);
      expect(updated.currencySymbol, s.currencySymbol);
    });
  });
}
