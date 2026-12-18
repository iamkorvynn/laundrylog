import 'package:material_ui/material_ui.dart';

/// Shared motion tokens and accessibility/test-safe helpers.
abstract final class Motion {
  static const Duration fast = Duration(milliseconds: 160);
  static const Duration standard = Duration(milliseconds: 280);
  static const Duration emphasized = Duration(milliseconds: 420);
  static const Duration chart = Duration(milliseconds: 650);
  static const Duration themeCrossFade = Duration(milliseconds: 350);

  static const Curve easeOut = Curves.easeOutCubic;
  static const Curve easeInOut = Curves.easeInOutCubic;
  static const Curve springCurve = Curves.easeOutBack;

  /// Optional test hook to suppress infinite ambient loops so `pumpAndSettle`
  /// always settles cleanly even when `disableAnimations` is left false.
  static bool disableAmbientLoops = false;

  /// True when OS / MediaQuery requests reduced motion.
  static bool isReduced(BuildContext context) {
    return MediaQuery.maybeDisableAnimationsOf(context) ?? false;
  }

  /// True when repeating ambient animations (shimmer, pulse, float) may run.
  static bool allowLoops(BuildContext context) {
    return !disableAmbientLoops && !isReduced(context);
  }

  /// Resolves [duration] to [Duration.zero] when reduced motion is enabled.
  static Duration of(BuildContext context, Duration duration) {
    return isReduced(context) ? Duration.zero : duration;
  }
}

/// Fade-through + subtle vertical slide route transition (no hard cuts).
class LaundryPageRoute<T> extends PageRouteBuilder<T> {
  LaundryPageRoute({
    required WidgetBuilder builder,
    super.settings,
    super.fullscreenDialog,
  }) : super(
          transitionDuration: Motion.standard,
          reverseTransitionDuration: Motion.fast,
          pageBuilder: (context, animation, secondaryAnimation) =>
              builder(context),
          transitionsBuilder: (context, animation, secondaryAnimation, child) {
            if (Motion.isReduced(context)) return child;
            final curved = CurvedAnimation(
              parent: animation,
              curve: Motion.easeOut,
              reverseCurve: Curves.easeInCubic,
            );
            final slide = Tween<Offset>(
              begin: fullscreenDialog
                  ? const Offset(0, 0.08)
                  : const Offset(0.04, 0),
              end: Offset.zero,
            ).animate(curved);
            return FadeTransition(
              opacity: curved,
              child: SlideTransition(position: slide, child: child),
            );
          },
        );
}

/// Presents a modal bottom sheet with spring-like entrance physics.
Future<T?> showSpringModalBottomSheet<T>({
  required BuildContext context,
  required WidgetBuilder builder,
  bool isScrollControlled = true,
}) {
  final reduced = Motion.isReduced(context);
  return showGeneralDialog<T>(
    context: context,
    barrierDismissible: true,
    barrierLabel: MaterialLocalizations.of(context).modalBarrierDismissLabel,
    barrierColor: Colors.black54,
    transitionDuration: reduced ? Duration.zero : Motion.emphasized,
    pageBuilder: (dialogContext, animation, secondaryAnimation) {
      return Align(
        alignment: Alignment.bottomCenter,
        child: Material(
          color: Colors.transparent,
          child: Padding(
            padding: EdgeInsets.only(
              bottom: isScrollControlled
                  ? MediaQuery.viewInsetsOf(dialogContext).bottom
                  : 0,
            ),
            child: builder(dialogContext),
          ),
        ),
      );
    },
    transitionBuilder: (context, animation, secondaryAnimation, child) {
      if (reduced) return child;
      final curve = CurvedAnimation(
        parent: animation,
        curve: Curves.easeOutBack,
        reverseCurve: Curves.easeInCubic,
      );
      return SlideTransition(
        position: Tween<Offset>(
          begin: const Offset(0, 0.25),
          end: Offset.zero,
        ).animate(curve),
        child: FadeTransition(
          opacity: CurvedAnimation(
            parent: animation,
            curve: const Interval(0, 0.65, curve: Curves.easeOut),
          ),
          child: child,
        ),
      );
    },
  );
}

/// Presents a dialog with spring scale + fade entrance.
Future<T?> showSpringDialog<T>({
  required BuildContext context,
  required WidgetBuilder builder,
  bool barrierDismissible = true,
}) {
  final reduced = Motion.isReduced(context);
  return showGeneralDialog<T>(
    context: context,
    barrierDismissible: barrierDismissible,
    barrierLabel: MaterialLocalizations.of(context).modalBarrierDismissLabel,
    barrierColor: Colors.black54,
    transitionDuration: reduced ? Duration.zero : Motion.standard,
    pageBuilder: (dialogContext, animation, secondaryAnimation) {
      return Center(child: builder(dialogContext));
    },
    transitionBuilder: (context, animation, secondaryAnimation, child) {
      if (reduced) return child;
      final scale = Tween<double>(begin: 0.90, end: 1.0).animate(
        CurvedAnimation(
          parent: animation,
          curve: Curves.easeOutBack,
          reverseCurve: Curves.easeInCubic,
        ),
      );
      final fade = CurvedAnimation(
        parent: animation,
        curve: const Interval(0, 0.7, curve: Curves.easeOut),
        reverseCurve: Curves.easeIn,
      );
      return FadeTransition(
        opacity: fade,
        child: ScaleTransition(scale: scale, child: child),
      );
    },
  );
}
