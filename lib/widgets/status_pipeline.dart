import 'package:material_ui/material_ui.dart';
import '../core/motion.dart';
import '../core/phosphor_icons.dart';
import '../models/laundry_status.dart';
import '../theme/app_theme.dart';
import 'press_scale.dart';

/// Compact 4-segment pipeline bar used inside list cards.
class CompactPipelineBar extends StatelessWidget {
  const CompactPipelineBar({
    super.key,
    required this.status,
    this.isOverdue = false,
  });

  final LaundryStatus status;
  final bool isOverdue;

  @override
  Widget build(BuildContext context) {
    final colors = LaundryColors.of(context);
    final activeColor =
        isOverdue ? colors.overdue : colors.forStatus(status);
    final inactiveColor = Theme.of(context).colorScheme.surfaceContainerHighest;

    return Row(
      children: [
        for (var i = 0; i < LaundryStatus.values.length; i++) ...[
          Expanded(
            child: AnimatedContainer(
              duration: Motion.of(context, Motion.standard),
              curve: Motion.easeOut,
              height: 6,
              decoration: BoxDecoration(
                color: i <= status.stepIndex ? activeColor : inactiveColor,
                borderRadius: BorderRadius.circular(99),
              ),
            ),
          ),
          if (i < LaundryStatus.values.length - 1) const SizedBox(width: 5),
        ],
      ],
    );
  }
}

/// Interactive full status pipeline stepper for the Bag Detail screen.
class StatusPipelineStepper extends StatelessWidget {
  const StatusPipelineStepper({
    super.key,
    required this.currentStatus,
    required this.onSelectStatus,
    this.isOverdue = false,
  });

  final LaundryStatus currentStatus;
  final ValueChanged<LaundryStatus> onSelectStatus;
  final bool isOverdue;

  @override
  Widget build(BuildContext context) {
    final colors = LaundryColors.of(context);
    final scheme = Theme.of(context).colorScheme;
    final currentIndex = currentStatus.stepIndex;

    return Row(
      children: [
        for (var i = 0; i < LaundryStatus.values.length; i++) ...[
          Expanded(
            child: _PipelineNode(
              status: LaundryStatus.values[i],
              isCompleted: i < currentIndex,
              isCurrent: i == currentIndex,
              accent: i == currentIndex && isOverdue
                  ? colors.overdue
                  : colors.forStatus(LaundryStatus.values[i]),
              onTap: () => onSelectStatus(LaundryStatus.values[i]),
            ),
          ),
          if (i < LaundryStatus.values.length - 1)
            SizedBox(
              width: 14,
              child: Padding(
                padding: const EdgeInsets.only(bottom: 20),
                child: AnimatedContainer(
                  duration: Motion.of(context, Motion.standard),
                  height: 2.5,
                  decoration: BoxDecoration(
                    color: i < currentIndex
                        ? colors.forStatus(currentStatus)
                        : scheme.surfaceContainerHighest,
                    borderRadius: BorderRadius.circular(99),
                  ),
                ),
              ),
            ),
        ],
      ],
    );
  }
}

class _PipelineNode extends StatelessWidget {
  const _PipelineNode({
    required this.status,
    required this.isCompleted,
    required this.isCurrent,
    required this.accent,
    required this.onTap,
  });

  final LaundryStatus status;
  final bool isCompleted;
  final bool isCurrent;
  final Color accent;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final filled = isCompleted || isCurrent;
    final bgColor = isCurrent
        ? accent
        : isCompleted
            ? accent.withValues(alpha: 0.16)
            : scheme.surfaceContainerHigh;
    final iconColor = isCurrent
        ? Colors.white
        : isCompleted
            ? accent
            : scheme.onSurfaceVariant;

    return Semantics(
      button: true,
      selected: isCurrent,
      label: '${status.label} stage${isCurrent ? ', current' : isCompleted ? ', completed' : ''}',
      child: PressScale(
        onTap: onTap,
        pressedScale: 0.92,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            AnimatedContainer(
              duration: Motion.of(context, Motion.standard),
              curve: Motion.easeOut,
              width: isCurrent ? 44 : 38,
              height: isCurrent ? 44 : 38,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: bgColor,
                border: Border.all(
                  color: filled
                      ? accent.withValues(alpha: isCurrent ? 1.0 : 0.4)
                      : Colors.transparent,
                  width: isCurrent ? 2.5 : 1.2,
                ),
                boxShadow: isCurrent
                    ? [
                        BoxShadow(
                          color: accent.withValues(alpha: 0.28),
                          blurRadius: 12,
                          offset: const Offset(0, 4),
                        ),
                      ]
                    : null,
              ),
              child: Center(
                child: AnimatedSwitcher(
                  duration: Motion.of(context, Motion.fast),
                  child: Icon(
                    isCompleted
                        ? PhosphorIconsBold.check
                        : isCurrent
                            ? status.filledIcon
                            : status.icon,
                    key: ValueKey('${status.name}-$isCompleted-$isCurrent'),
                    size: isCurrent ? 20 : 17,
                    color: iconColor,
                  ),
                ),
              ),
            ),
            const SizedBox(height: 6),
            Text(
              status.label,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                fontSize: 11,
                fontWeight: isCurrent ? FontWeight.w700 : FontWeight.w500,
                color: isCurrent
                    ? scheme.onSurface
                    : scheme.onSurfaceVariant,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
