import 'package:material_ui/material_ui.dart';
import '../core/motion.dart';
import '../core/phosphor_icons.dart';
import '../models/laundry_status.dart';
import '../theme/app_theme.dart';

/// Compact pill displaying a bag's current [LaundryStatus].
class StatusBadge extends StatelessWidget {
  const StatusBadge({
    super.key,
    required this.status,
    this.compact = false,
  });

  final LaundryStatus status;
  final bool compact;

  @override
  Widget build(BuildContext context) {
    final color = LaundryColors.of(context).forStatus(status);
    return Semantics(
      label: 'Status: ${status.label}',
      child: AnimatedContainer(
        duration: Motion.of(context, Motion.fast),
        padding: EdgeInsets.symmetric(
          horizontal: compact ? 8 : 10,
          vertical: compact ? 4 : 5,
        ),
        decoration: BoxDecoration(
          color: color.withValues(alpha: 0.13),
          borderRadius: BorderRadius.circular(99),
          border: Border.all(color: color.withValues(alpha: 0.25)),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(status.filledIcon, size: compact ? 13 : 14, color: color),
            const SizedBox(width: 5),
            Text(
              status.label,
              style: TextStyle(
                fontSize: compact ? 11 : 12,
                fontWeight: FontWeight.w700,
                color: color,
                letterSpacing: 0.1,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Highlighted badge for overdue laundry bags with optional gentle pulse.
class OverdueBadge extends StatefulWidget {
  const OverdueBadge({
    super.key,
    required this.overdueDays,
  });

  final int overdueDays;

  @override
  State<OverdueBadge> createState() => _OverdueBadgeState();
}

class _OverdueBadgeState extends State<OverdueBadge>
    with SingleTickerProviderStateMixin {
  AnimationController? _pulse;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final allow = Motion.allowLoops(context);
    if (allow && _pulse == null) {
      _pulse = AnimationController(
        vsync: this,
        duration: const Duration(milliseconds: 1100),
      )..repeat(reverse: true);
    } else if (!allow && _pulse != null) {
      _pulse!.dispose();
      _pulse = null;
    }
  }

  @override
  void dispose() {
    _pulse?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final overdueColor = LaundryColors.of(context).overdue;
    final label = widget.overdueDays <= 1
        ? '1d overdue'
        : '${widget.overdueDays}d overdue';

    Widget dot = Container(
      width: 7,
      height: 7,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: overdueColor,
      ),
    );
    final ctrl = _pulse;
    if (ctrl != null) {
      dot = FadeTransition(
        opacity: Tween<double>(begin: 0.45, end: 1.0).animate(ctrl),
        child: dot,
      );
    }

    return Semantics(
      label: widget.overdueDays <= 1
          ? '1 day overdue'
          : '${widget.overdueDays} days overdue',
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 4),
        decoration: BoxDecoration(
          color: overdueColor.withValues(alpha: 0.13),
          borderRadius: BorderRadius.circular(99),
          border: Border.all(color: overdueColor.withValues(alpha: 0.35)),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            dot,
            const SizedBox(width: 5),
            Icon(PhosphorIconsBold.warning, size: 11, color: overdueColor),
            const SizedBox(width: 4),
            Text(
              label,
              style: TextStyle(
                fontSize: 11,
                fontWeight: FontWeight.w700,
                color: overdueColor,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
