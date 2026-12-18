import 'package:material_ui/material_ui.dart';

/// Curated accent colour palettes persisted in Settings.
class AccentPalette {
  const AccentPalette({
    required this.key,
    required this.label,
    required this.seed,
  });

  final String key;
  final String label;
  final Color seed;

  static const AccentPalette oceanTeal = AccentPalette(
    key: 'ocean_teal',
    label: 'Ocean Teal',
    seed: Color(0xFF0E7C7B),
  );

  static const AccentPalette indigoWash = AccentPalette(
    key: 'indigo_wash',
    label: 'Indigo Wash',
    seed: Color(0xFF4F46E5),
  );

  static const AccentPalette freshSage = AccentPalette(
    key: 'fresh_sage',
    label: 'Fresh Sage',
    seed: Color(0xFF3D7A5A),
  );

  static const AccentPalette terracottaTag = AccentPalette(
    key: 'terracotta_tag',
    label: 'Terracotta',
    seed: Color(0xFFC2593F),
  );

  static const AccentPalette slateBlue = AccentPalette(
    key: 'slate_blue',
    label: 'Slate Blue',
    seed: Color(0xFF3B6EA5),
  );

  static const AccentPalette plumRinse = AccentPalette(
    key: 'plum_rinse',
    label: 'Plum Rinse',
    seed: Color(0xFF7C3F78),
  );

  static const List<AccentPalette> all = [
    oceanTeal,
    indigoWash,
    freshSage,
    terracottaTag,
    slateBlue,
    plumRinse,
  ];

  static AccentPalette fromKey(String? key) {
    if (key == null) return oceanTeal;
    for (final palette in all) {
      if (palette.key == key) return palette;
    }
    return oceanTeal;
  }
}

/// Supported currency choices for laundry spend tracking.
class CurrencyOption {
  const CurrencyOption({
    required this.code,
    required this.symbol,
    required this.label,
  });

  final String code;
  final String symbol;
  final String label;

  static const List<CurrencyOption> all = [
    CurrencyOption(code: 'INR', symbol: '₹', label: 'Indian Rupee (₹)'),
    CurrencyOption(code: 'USD', symbol: '\$', label: 'US Dollar (\$)'),
    CurrencyOption(code: 'EUR', symbol: '€', label: 'Euro (€)'),
    CurrencyOption(code: 'GBP', symbol: '£', label: 'British Pound (£)'),
  ];

  static CurrencyOption fromSymbol(String? symbol) {
    for (final opt in all) {
      if (opt.symbol == symbol) return opt;
    }
    return all.first;
  }
}

/// Persisted user preferences stored in SQLite `app_settings`.
class AppSettings {
  const AppSettings({
    this.themeMode = ThemeMode.system,
    this.accentKey = 'ocean_teal',
    this.onboardingCompleted = false,
    this.currencySymbol = '₹',
    this.defaultTurnaroundDays = 2,
    this.defaultVendor = '',
    this.notificationsEnabled = true,
    this.reminderHour = 9,
    this.reminderMinute = 0,
  });

  final ThemeMode themeMode;
  final String accentKey;
  final bool onboardingCompleted;
  final String currencySymbol;
  final int defaultTurnaroundDays;
  final String defaultVendor;
  final bool notificationsEnabled;
  final int reminderHour;
  final int reminderMinute;

  AccentPalette get accent => AccentPalette.fromKey(accentKey);

  TimeOfDay get reminderTimeOfDay =>
      TimeOfDay(hour: reminderHour, minute: reminderMinute);

  AppSettings copyWith({
    ThemeMode? themeMode,
    String? accentKey,
    bool? onboardingCompleted,
    String? currencySymbol,
    int? defaultTurnaroundDays,
    String? defaultVendor,
    bool? notificationsEnabled,
    int? reminderHour,
    int? reminderMinute,
  }) {
    return AppSettings(
      themeMode: themeMode ?? this.themeMode,
      accentKey: accentKey ?? this.accentKey,
      onboardingCompleted: onboardingCompleted ?? this.onboardingCompleted,
      currencySymbol: currencySymbol ?? this.currencySymbol,
      defaultTurnaroundDays:
          defaultTurnaroundDays ?? this.defaultTurnaroundDays,
      defaultVendor: defaultVendor ?? this.defaultVendor,
      notificationsEnabled: notificationsEnabled ?? this.notificationsEnabled,
      reminderHour: reminderHour ?? this.reminderHour,
      reminderMinute: reminderMinute ?? this.reminderMinute,
    );
  }

  /// Serializes settings into key-value pairs for SQLite storage.
  Map<String, String> toEntries() => {
        'theme_mode': themeMode.name,
        'accent_color': accentKey,
        'onboarding_completed': onboardingCompleted ? 'true' : 'false',
        'currency_symbol': currencySymbol,
        'default_turnaround_days': defaultTurnaroundDays.toString(),
        'default_vendor': defaultVendor,
        'notifications_enabled': notificationsEnabled ? 'true' : 'false',
        'reminder_hour': reminderHour.toString(),
        'reminder_minute': reminderMinute.toString(),
      };

  /// Parses settings from SQLite key-value map with safe fallbacks.
  factory AppSettings.fromEntries(Map<String, String> map) {
    final modeRaw = map['theme_mode'];
    final mode = switch (modeRaw) {
      'light' => ThemeMode.light,
      'dark' => ThemeMode.dark,
      _ => ThemeMode.system,
    };
    final turnaround = int.tryParse(map['default_turnaround_days'] ?? '') ?? 2;
    final hour = int.tryParse(map['reminder_hour'] ?? '') ?? 9;
    final minute = int.tryParse(map['reminder_minute'] ?? '') ?? 0;
    final symbolRaw = map['currency_symbol'];
    final symbol = CurrencyOption.all.any((c) => c.symbol == symbolRaw)
        ? symbolRaw!
        : '₹';
    return AppSettings(
      themeMode: mode,
      accentKey: AccentPalette.fromKey(map['accent_color']).key,
      onboardingCompleted: map['onboarding_completed'] == 'true',
      currencySymbol: symbol,
      defaultTurnaroundDays: turnaround.clamp(1, 30),
      defaultVendor: (map['default_vendor'] ?? '').trim(),
      notificationsEnabled: map['notifications_enabled'] != 'false',
      reminderHour: hour.clamp(0, 23),
      reminderMinute: minute.clamp(0, 59),
    );
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is AppSettings &&
        other.themeMode == themeMode &&
        other.accentKey == accentKey &&
        other.onboardingCompleted == onboardingCompleted &&
        other.currencySymbol == currencySymbol &&
        other.defaultTurnaroundDays == defaultTurnaroundDays &&
        other.defaultVendor == defaultVendor &&
        other.notificationsEnabled == notificationsEnabled &&
        other.reminderHour == reminderHour &&
        other.reminderMinute == reminderMinute;
  }

  @override
  int get hashCode => Object.hash(
        themeMode,
        accentKey,
        onboardingCompleted,
        currencySymbol,
        defaultTurnaroundDays,
        defaultVendor,
        notificationsEnabled,
        reminderHour,
        reminderMinute,
      );
}
