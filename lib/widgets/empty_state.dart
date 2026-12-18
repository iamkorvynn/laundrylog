import 'package:flutter_animate/flutter_animate.dart';
import 'package:material_ui/material_ui.dart';
import '../core/motion.dart';

/// Animated empty state placeholder with Phosphor icon and optional action.
class AnimatedEmptyState extends StatefulWidget {
  const AnimatedEmptyState({
    super.key,
    required this.icon,
    required this.title,
    required this.subtitle,
    this.actionLabel,
    this.actionIcon,
    this.onAction,
  });

  final IconData icon;
  final String title;
  final String subtitle;
  final String? actionLabel;
  final IconData? actionIcon;
  final VoidCallback? onAction;

  @override
  State<AnimatedEmptyState> createState() => _AnimatedEmptyStateState();
}

class _AnimatedEmptyStateState extends State<AnimatedEmptyState>
    with SingleTickerProviderStateMixin {
  AnimationController? _floatController;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final allow = Motion.allowLoops(context);
    if (allow && _floatController == null) {
      _floatController = AnimationController(
        vsync: this,
        duration: const Duration(milliseconds: 2200),
      )..repeat(reverse: true);
    } else if (!allow && _floatController != null) {
      _floatController!.dispose();
      _floatController = null;
    }
  }

  @override
  void dispose() {
    _floatController?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final reduced = Motion.isReduced(context);

    Widget iconBadge = Container(
      width: 96,
      height: 96,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: scheme.primaryContainer.withValues(alpha: 0.55),
        border: Border.all(
          color: scheme.primary.withValues(alpha: 0.18),
          width: 1.5,
        ),
      ),
      child: Center(
        child: Container(
          width: 66,
          height: 66,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: scheme.surface,
            boxShadow: [
              BoxShadow(
                color: scheme.primary.withValues(alpha: 0.10),
                blurRadius: 16,
                offset: const Offset(0, 6),
              ),
            ],
          ),
          child: Icon(
            widget.icon,
            size: 32,
            color: scheme.primary,
          ),
        ),
      ),
    );

    final ctrl = _floatController;
    if (ctrl != null) {
      iconBadge = AnimatedBuilder(
        animation: ctrl,
        builder: (context, child) {
          final dy = -6.0 * Curves.easeInOut.transform(ctrl.value);
          return Transform.translate(offset: Offset(0, dy), child: child);
        },
        child: iconBadge,
      );
    }

    final column = Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        iconBadge,
        const SizedBox(height: 20),
        Text(
          widget.title,
          textAlign: TextAlign.center,
          style: theme.textTheme.titleLarge?.copyWith(
            fontWeight: FontWeight.w700,
            letterSpacing: -0.3,
          ),
        ),
        const SizedBox(height: 8),
        ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 300),
          child: Text(
            widget.subtitle,
            textAlign: TextAlign.center,
            style: theme.textTheme.bodyMedium?.copyWith(
              color: scheme.onSurfaceVariant,
              height: 1.45,
            ),
          ),
        ),
        if (widget.actionLabel != null && widget.onAction != null) ...[
          const SizedBox(height: 22),
          FilledButton.icon(
            onPressed: widget.onAction,
            icon: widget.actionIcon != null
                ? Icon(widget.actionIcon, size: 18)
                : const SizedBox.shrink(),
            label: Text(widget.actionLabel!),
          ),
        ],
      ],
    );

    return Semantics(
      container: true,
      child: Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: 28, vertical: 24),
          child: reduced
              ? column
              : column
                  .animate()
                  .fadeIn(duration: Motion.standard, curve: Motion.easeOut)
                  .slideY(begin: 0.06, end: 0, duration: Motion.standard),
        ),
      ),
    );
  }
}
