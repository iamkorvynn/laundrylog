import 'package:material_ui/material_ui.dart';
import '../core/motion.dart';
import '../core/phosphor_icons.dart';
import '../theme/app_theme.dart';

/// Shows an animated success or error snackbar with a Phosphor icon.
void showFeedbackSnackBar(
  BuildContext context, {
  required String message,
  bool isError = false,
  String? actionLabel,
  VoidCallback? onAction,
  Duration duration = const Duration(seconds: 3),
}) {
  final messenger = ScaffoldMessenger.maybeOf(context);
  if (messenger == null) return;
  final colors = LaundryColors.of(context);
  final iconColor = isError ? const Color(0xFFFCA5A5) : colors.success;

  messenger
    ..hideCurrentSnackBar()
    ..showSnackBar(
      SnackBar(
        duration: duration,
        content: Semantics(
          liveRegion: true,
          child: Row(
            children: [
              Icon(
                isError
                    ? PhosphorIconsFill.warningCircle
                    : PhosphorIconsFill.checkCircle,
                color: iconColor,
                size: 19,
              ),
              const SizedBox(width: 10),
              Expanded(child: Text(message)),
            ],
          ),
        ),
        action: actionLabel != null && onAction != null
            ? SnackBarAction(label: actionLabel, onPressed: onAction)
            : null,
      ),
    );
}

/// Finite horizontal shake wrapper used to signal form validation errors.
class ShakeOnTrigger extends StatefulWidget {
  const ShakeOnTrigger({
    super.key,
    required this.triggerCount,
    required this.child,
  });

  final int triggerCount;
  final Widget child;

  @override
  State<ShakeOnTrigger> createState() => _ShakeOnTriggerState();
}

class _ShakeOnTriggerState extends State<ShakeOnTrigger>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 360),
  );

  @override
  void didUpdateWidget(covariant ShakeOnTrigger oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.triggerCount != oldWidget.triggerCount &&
        !Motion.isReduced(context)) {
      _controller.forward(from: 0);
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _controller,
      builder: (context, child) {
        final t = _controller.value;
        final offset = t == 0 || t == 1
            ? 0.0
            : (1 - t) * 8.0 * _sinApprox(t * 6);
        return Transform.translate(offset: Offset(offset, 0), child: child);
      },
      child: widget.child,
    );
  }

  // Lightweight periodic triangle-sine wave without extra math import.
  double _sinApprox(double x) {
    final mod = x % 2;
    return mod < 1 ? (mod < 0.5 ? mod * 2 : (1 - mod) * 2) : -(mod < 1.5 ? (mod - 1) * 2 : (2 - mod) * 2);
  }
}
