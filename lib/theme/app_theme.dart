import 'package:material_ui/material_ui.dart';
import '../models/app_settings.dart';
import '../models/laundry_status.dart';

/// Semantic theme extension holding status pipeline & overdue colors.
@immutable
class LaundryColors extends ThemeExtension<LaundryColors> {
  const LaundryColors({
    required this.queued,
    required this.washing,
    required this.ready,
    required this.collected,
    required this.overdue,
    required this.success,
    required this.cardBorder,
    required this.subtleSurface,
  });

  final Color queued;
  final Color washing;
  final Color ready;
  final Color collected;
  final Color overdue;
  final Color success;
  final Color cardBorder;
  final Color subtleSurface;

  Color forStatus(LaundryStatus status) {
    switch (status) {
      case LaundryStatus.queued:
        return queued;
      case LaundryStatus.washing:
        return washing;
      case LaundryStatus.ready:
        return ready;
      case LaundryStatus.collected:
        return collected;
    }
  }

  static const LaundryColors light = LaundryColors(
    queued: Color(0xFFB45309),
    washing: Color(0xFF0284C7),
    ready: Color(0xFF059669),
    collected: Color(0xFF475569),
    overdue: Color(0xFFDC2626),
    success: Color(0xFF059669),
    cardBorder: Color(0xFFE3E7E4),
    subtleSurface: Color(0xFFF0F3F1),
  );

  static const LaundryColors dark = LaundryColors(
    queued: Color(0xFFFBBF24),
    washing: Color(0xFF38BDF8),
    ready: Color(0xFF34D399),
    collected: Color(0xFF94A3B8),
    overdue: Color(0xFFF87171),
    success: Color(0xFF34D399),
    cardBorder: Color(0xFF283138),
    subtleSurface: Color(0xFF1A2126),
  );

  static LaundryColors of(BuildContext context) =>
      Theme.of(context).extension<LaundryColors>() ?? light;

  @override
  LaundryColors copyWith({
    Color? queued,
    Color? washing,
    Color? ready,
    Color? collected,
    Color? overdue,
    Color? success,
    Color? cardBorder,
    Color? subtleSurface,
  }) {
    return LaundryColors(
      queued: queued ?? this.queued,
      washing: washing ?? this.washing,
      ready: ready ?? this.ready,
      collected: collected ?? this.collected,
      overdue: overdue ?? this.overdue,
      success: success ?? this.success,
      cardBorder: cardBorder ?? this.cardBorder,
      subtleSurface: subtleSurface ?? this.subtleSurface,
    );
  }

  @override
  LaundryColors lerp(ThemeExtension<LaundryColors>? other, double t) {
    if (other is! LaundryColors) return this;
    return LaundryColors(
      queued: Color.lerp(queued, other.queued, t)!,
      washing: Color.lerp(washing, other.washing, t)!,
      ready: Color.lerp(ready, other.ready, t)!,
      collected: Color.lerp(collected, other.collected, t)!,
      overdue: Color.lerp(overdue, other.overdue, t)!,
      success: Color.lerp(success, other.success, t)!,
      cardBorder: Color.lerp(cardBorder, other.cardBorder, t)!,
      subtleSurface: Color.lerp(subtleSurface, other.subtleSurface, t)!,
    );
  }
}

/// Material 3 theme builder for LaundryLog supporting light, dark, and accent palettes.
abstract final class AppTheme {
  static ThemeData light(AccentPalette palette) =>
      _build(Brightness.light, palette.seed);

  static ThemeData dark(AccentPalette palette) =>
      _build(Brightness.dark, palette.seed);

  static ThemeData _build(Brightness brightness, Color seed) {
    final isDark = brightness == Brightness.dark;
    final laundryColors = isDark ? LaundryColors.dark : LaundryColors.light;

    final baseScheme = ColorScheme.fromSeed(
      seedColor: seed,
      brightness: brightness,
    );

    final scaffoldBg = isDark ? const Color(0xFF0F1417) : const Color(0xFFF6F7F5);
    final surface = isDark ? const Color(0xFF161D22) : const Color(0xFFFFFFFF);
    final surfaceContainer =
        isDark ? const Color(0xFF1D252B) : const Color(0xFFEEF1EF);

    final scheme = baseScheme.copyWith(
      surface: surface,
      surfaceContainerLowest: isDark ? const Color(0xFF0B0F12) : Colors.white,
      surfaceContainerLow: isDark ? const Color(0xFF141B20) : const Color(0xFFF8F9F8),
      surfaceContainer: surfaceContainer,
      surfaceContainerHigh:
          isDark ? const Color(0xFF232D34) : const Color(0xFFE6EAE7),
      surfaceContainerHighest:
          isDark ? const Color(0xFF2A353D) : const Color(0xFFDDE2DF),
      outlineVariant: laundryColors.cardBorder,
    );

    const cardRadius = BorderRadius.all(Radius.circular(18));
    const inputRadius = BorderRadius.all(Radius.circular(14));

    return ThemeData(
      useMaterial3: true,
      brightness: brightness,
      colorScheme: scheme,
      scaffoldBackgroundColor: scaffoldBg,
      extensions: [laundryColors],
      appBarTheme: AppBarTheme(
        backgroundColor: scaffoldBg,
        surfaceTintColor: Colors.transparent,
        scrolledUnderElevation: 0,
        centerTitle: false,
        titleTextStyle: TextStyle(
          fontSize: 22,
          fontWeight: FontWeight.w700,
          letterSpacing: -0.4,
          color: scheme.onSurface,
        ),
        iconTheme: IconThemeData(color: scheme.onSurface),
      ),
      cardTheme: CardThemeData(
        color: surface,
        elevation: 0,
        margin: EdgeInsets.zero,
        shape: RoundedRectangleBorder(
          borderRadius: cardRadius,
          side: BorderSide(color: laundryColors.cardBorder, width: 1),
        ),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: surfaceContainer,
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
        border: const OutlineInputBorder(
          borderRadius: inputRadius,
          borderSide: BorderSide.none,
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: inputRadius,
          borderSide: BorderSide(color: laundryColors.cardBorder, width: 1),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: inputRadius,
          borderSide: BorderSide(color: scheme.primary, width: 1.6),
        ),
        errorBorder: OutlineInputBorder(
          borderRadius: inputRadius,
          borderSide: BorderSide(color: scheme.error, width: 1.2),
        ),
        focusedErrorBorder: OutlineInputBorder(
          borderRadius: inputRadius,
          borderSide: BorderSide(color: scheme.error, width: 1.6),
        ),
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          minimumSize: const Size(0, 48),
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
          shape: const RoundedRectangleBorder(
            borderRadius: BorderRadius.all(Radius.circular(14)),
          ),
          textStyle: const TextStyle(
            fontSize: 15,
            fontWeight: FontWeight.w600,
            letterSpacing: -0.1,
          ),
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          minimumSize: const Size(0, 46),
          padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 10),
          shape: const RoundedRectangleBorder(
            borderRadius: BorderRadius.all(Radius.circular(14)),
          ),
          side: BorderSide(color: laundryColors.cardBorder, width: 1.2),
          textStyle: const TextStyle(
            fontSize: 14,
            fontWeight: FontWeight.w600,
          ),
        ),
      ),
      chipTheme: ChipThemeData(
        shape: const StadiumBorder(),
        side: BorderSide(color: laundryColors.cardBorder),
        backgroundColor: surface,
        selectedColor: scheme.primaryContainer,
        labelStyle: TextStyle(
          fontSize: 13,
          fontWeight: FontWeight.w600,
          color: scheme.onSurface,
        ),
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      ),
      navigationBarTheme: NavigationBarThemeData(
        backgroundColor: surface,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        height: 70,
        indicatorColor: scheme.primaryContainer,
        labelTextStyle: WidgetStateProperty.resolveWith((states) {
          final selected = states.contains(WidgetState.selected);
          return TextStyle(
            fontSize: 12,
            fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
            color: selected ? scheme.primary : scheme.onSurfaceVariant,
          );
        }),
      ),
      floatingActionButtonTheme: FloatingActionButtonThemeData(
        backgroundColor: scheme.primary,
        foregroundColor: scheme.onPrimary,
        elevation: 2,
        shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.all(Radius.circular(18)),
        ),
      ),
      snackBarTheme: SnackBarThemeData(
        behavior: SnackBarBehavior.floating,
        shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.all(Radius.circular(14)),
        ),
        backgroundColor: isDark ? const Color(0xFF28323A) : const Color(0xFF1D2429),
        contentTextStyle: const TextStyle(
          color: Colors.white,
          fontSize: 14,
          fontWeight: FontWeight.w500,
        ),
        actionTextColor: isDark ? scheme.primary : const Color(0xFF7CE2DE),
      ),
      dividerTheme: DividerThemeData(
        color: laundryColors.cardBorder,
        thickness: 1,
        space: 1,
      ),
    );
  }
}
