import 'package:flutter_animate/flutter_animate.dart';
import 'package:material_ui/material_ui.dart';
import '../core/motion.dart';
import '../core/phosphor_icons.dart';

/// Animated startup splash screen displaying the LaundryLog emblem.
class SplashScreen extends StatelessWidget {
  const SplashScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final reduced = Motion.isReduced(context);

    Widget emblem = Semantics(
      label: 'LaundryLog app logo',
      image: true,
      child: Container(
        width: 96,
        height: 96,
        decoration: BoxDecoration(
          color: scheme.primary,
          borderRadius: BorderRadius.circular(28),
          boxShadow: [
            BoxShadow(
              color: scheme.primary.withValues(alpha: 0.28),
              blurRadius: 28,
              offset: const Offset(0, 10),
            ),
          ],
        ),
        child: Center(
          child: Icon(
            PhosphorIconsFill.washingMachine,
            size: 48,
            color: scheme.onPrimary,
          ),
        ),
      ),
    );

    Widget title = Text(
      'LaundryLog',
      style: theme.textTheme.headlineMedium?.copyWith(
        fontWeight: FontWeight.w800,
        letterSpacing: -0.6,
        color: scheme.onSurface,
      ),
    );

    Widget tagline = Text(
      'Hostel laundry, neatly tracked.',
      style: theme.textTheme.bodyMedium?.copyWith(
        color: scheme.onSurfaceVariant,
      ),
    );

    if (!reduced) {
      emblem = emblem
          .animate()
          .scale(
            begin: const Offset(0.75, 0.75),
            end: const Offset(1, 1),
            duration: Motion.emphasized,
            curve: Curves.easeOutBack,
          )
          .fadeIn(duration: Motion.standard);
      title = title
          .animate()
          .fadeIn(delay: 100.ms, duration: Motion.standard)
          .slideY(begin: 0.2, end: 0, duration: Motion.standard);
      tagline = tagline
          .animate()
          .fadeIn(delay: 180.ms, duration: Motion.standard);
    }

    return Scaffold(
      backgroundColor: theme.scaffoldBackgroundColor,
      body: Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            emblem,
            const SizedBox(height: 22),
            title,
            const SizedBox(height: 6),
            tagline,
          ],
        ),
      ),
    );
  }
}
