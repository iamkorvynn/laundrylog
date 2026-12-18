import 'package:flutter_test/flutter_test.dart';
import 'package:laundrylog/models/app_settings.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  test('AppSettings default values are sensible for hostel users', () {
    const s = AppSettings();
    expect(s.themeMode, ThemeMode.system);
    expect(s.accentKey, 'ocean_teal');
    expect(s.onboardingCompleted, isFalse);
    expect(s.currencySymbol, '₹');
    expect(s.defaultTurnaroundDays, 2);
    expect(s.defaultVendor, isEmpty);
    expect(s.notificationsEnabled, isTrue);
    expect(s.reminderHour, 9);
    expect(s.reminderMinute, 0);
  });

  test('AppSettings copyWith overrides themeMode without altering accent', () {
    const base = AppSettings(accentKey: 'indigo_wash');
    final next = base.copyWith(themeMode: ThemeMode.dark);
    expect(next.themeMode, ThemeMode.dark);
    expect(next.accentKey, 'indigo_wash');
  });
}
