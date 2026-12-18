import 'package:flutter_test/flutter_test.dart';
import 'package:laundrylog/models/app_settings.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  group('AccentPalette and CurrencyOption edge cases', () {
    test('all accent keys are unique and non-empty', () {
      final keys = {for (final p in AccentPalette.all) p.key};
      expect(keys.length, AccentPalette.all.length);
      expect(keys.every((k) => k.isNotEmpty), isTrue);
    });

    test('all accent seeds are fully opaque', () {
      for (final p in AccentPalette.all) {
        expect(p.seed.a, 1.0);
        expect(p.label, isNotEmpty);
      }
    });

    test('fromKey returns exact palette for every known key', () {
      for (final p in AccentPalette.all) {
        expect(AccentPalette.fromKey(p.key), p);
      }
    });

    test('fromKey falls back to oceanTeal for null, empty, or unknown', () {
      expect(AccentPalette.fromKey(null), AccentPalette.oceanTeal);
      expect(AccentPalette.fromKey(''), AccentPalette.oceanTeal);
      expect(AccentPalette.fromKey('neon_pink'), AccentPalette.oceanTeal);
    });

    test('currency symbols and codes are unique', () {
      final codes = {for (final c in CurrencyOption.all) c.code};
      final symbols = {for (final c in CurrencyOption.all) c.symbol};
      expect(codes.length, CurrencyOption.all.length);
      expect(symbols.length, CurrencyOption.all.length);
    });

    test('CurrencyOption.fromSymbol resolves known symbols and falls back to INR', () {
      for (final c in CurrencyOption.all) {
        expect(CurrencyOption.fromSymbol(c.symbol), c);
      }
      expect(CurrencyOption.fromSymbol(null).code, 'INR');
      expect(CurrencyOption.fromSymbol('¥').code, 'INR');
    });
  });

  group('AppSettings edge cases', () {
    test('fromEntries clamps out-of-range turnaround, hour, and minute', () {
      final s = AppSettings.fromEntries(const {
        'default_turnaround_days': '-5',
        'reminder_hour': '99',
        'reminder_minute': '-12',
      });
      expect(s.defaultTurnaroundDays, 1);
      expect(s.reminderHour, 23);
      expect(s.reminderMinute, 0);

      final high = AppSettings.fromEntries(const {
        'default_turnaround_days': '120',
      });
      expect(high.defaultTurnaroundDays, 30);
    });

    test('fromEntries defaults notificationsEnabled to true unless explicitly false', () {
      expect(
        AppSettings.fromEntries(const {}).notificationsEnabled,
        isTrue,
      );
      expect(
        AppSettings.fromEntries(const {'notifications_enabled': 'yes'})
            .notificationsEnabled,
        isTrue,
      );
      expect(
        AppSettings.fromEntries(const {'notifications_enabled': 'false'})
            .notificationsEnabled,
        isFalse,
      );
    });

    test('fromEntries handles invalid numeric strings safely', () {
      final s = AppSettings.fromEntries(const {
        'default_turnaround_days': 'abc',
        'reminder_hour': 'nope',
        'reminder_minute': 'xyz',
      });
      expect(s.defaultTurnaroundDays, 2);
      expect(s.reminderHour, 9);
      expect(s.reminderMinute, 0);
    });

    test('reminderTimeOfDay matches reminderHour and reminderMinute', () {
      const s = AppSettings(reminderHour: 18, reminderMinute: 45);
      expect(s.reminderTimeOfDay, const TimeOfDay(hour: 18, minute: 45));
    });

    test('toEntries and fromEntries preserve every field exactly', () {
      const original = AppSettings(
        themeMode: ThemeMode.light,
        accentKey: 'plum_rinse',
        onboardingCompleted: true,
        currencySymbol: '£',
        defaultTurnaroundDays: 4,
        defaultVendor: 'East Block Wash',
        notificationsEnabled: false,
        reminderHour: 7,
        reminderMinute: 15,
      );
      final roundTripped = AppSettings.fromEntries(original.toEntries());
      expect(roundTripped, original);
      expect(roundTripped.hashCode, original.hashCode);
    });
  });
}
