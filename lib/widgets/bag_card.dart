import 'package:material_ui/material_ui.dart';
import '../core/formatters.dart';
import '../core/phosphor_icons.dart';
import '../models/laundry_bag.dart';
import '../models/laundry_status.dart';
import '../theme/app_theme.dart';
import 'color_swatch.dart';
import 'press_scale.dart';
import 'status_badge.dart';
import 'status_pipeline.dart';

/// Rich, tactile card summarizing a single hostel laundry bag.
class BagCard extends StatelessWidget {
  const BagCard({
    super.key,
    required this.bag,
    required this.now,
    required this.currencySymbol,
    required this.onTap,
    this.onAdvanceStatus,
    this.onDuplicate,
    this.onDelete,
  });

  final LaundryBag bag;
  final DateTime now;
  final String currencySymbol;
  final VoidCallback onTap;
  final VoidCallback? onAdvanceStatus;
  final VoidCallback? onDuplicate;
  final VoidCallback? onDelete;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final colors = LaundryColors.of(context);
    final isOverdue = bag.isOverdueAt(now);
    final overdueDays = bag.overdueDaysAt(now);
    final nextStatus = bag.status.next;

    final borderColor = isOverdue
        ? colors.overdue.withValues(alpha: 0.48)
        : colors.cardBorder;

    return Semantics(
      container: true,
      label: '${bag.title}, ${bag.bagCode}, ${isOverdue ? 'overdue' : bag.status.label}',
      child: PressScale(
        onTap: onTap,
        pressedScale: 0.982,
        child: Container(
        decoration: BoxDecoration(
          color: scheme.surface,
          borderRadius: BorderRadius.circular(18),
          border: Border.all(
            color: borderColor,
            width: isOverdue ? 1.4 : 1.0,
          ),
          boxShadow: isOverdue
              ? [
                  BoxShadow(
                    color: colors.overdue.withValues(alpha: 0.08),
                    blurRadius: 14,
                    offset: const Offset(0, 4),
                  ),
                ]
              : null,
        ),
        padding: const EdgeInsets.all(15),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Flexible(
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Flexible(
                        child: Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 8,
                            vertical: 4,
                          ),
                          decoration: BoxDecoration(
                            color: scheme.surfaceContainerHigh,
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Icon(
                                PhosphorIconsRegular.tag,
                                size: 12,
                                color: scheme.onSurfaceVariant,
                              ),
                              const SizedBox(width: 4),
                              Flexible(
                                child: Text(
                                  bag.bagCode,
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: TextStyle(
                                    fontSize: 11,
                                    fontWeight: FontWeight.w700,
                                    letterSpacing: 0.3,
                                    color: scheme.onSurfaceVariant,
                                    fontFeatures: const [
                                      FontFeature.tabularFigures(),
                                    ],
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                      const SizedBox(width: 6),
                      if (isOverdue)
                        OverdueBadge(overdueDays: overdueDays)
                      else
                        StatusBadge(status: bag.status, compact: true),
                    ],
                  ),
                ),
                if (bag.cost > 0) ...[
                  const SizedBox(width: 8),
                  Text(
                    LaundryFormatters.currency(bag.cost, currencySymbol),
                    style: theme.textTheme.titleSmall?.copyWith(
                      fontWeight: FontWeight.w800,
                      color: scheme.onSurface,
                      fontFeatures: const [FontFeature.tabularFigures()],
                    ),
                  ),
                ],
              ],
            ),
            const SizedBox(height: 11),
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        bag.title,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: theme.textTheme.titleMedium?.copyWith(
                          fontWeight: FontWeight.w700,
                          letterSpacing: -0.2,
                        ),
                      ),
                      const SizedBox(height: 3),
                      Wrap(
                        spacing: 10,
                        runSpacing: 2,
                        crossAxisAlignment: WrapCrossAlignment.center,
                        children: [
                          if (bag.vendorName != null &&
                              bag.vendorName!.isNotEmpty)
                            _MetaItem(
                              icon: PhosphorIconsRegular.storefront,
                              label: bag.vendorName!,
                            ),
                          _MetaItem(
                            icon: PhosphorIconsRegular.tShirt,
                            label:
                                LaundryFormatters.itemCount(bag.totalItemCount),
                          ),
                          if (bag.reminderEnabled && bag.status.isActive)
                            Icon(
                              PhosphorIconsFill.bell,
                              size: 13,
                              color: scheme.primary.withValues(alpha: 0.78),
                            ),
                        ],
                      ),
                    ],
                  ),
                ),
                if (bag.distinctColors.isNotEmpty) ...[
                  const SizedBox(width: 8),
                  ColorSwatchRow(colorNames: bag.distinctColors, dotSize: 15),
                ],
              ],
            ),
            const SizedBox(height: 12),
            CompactPipelineBar(status: bag.status, isOverdue: isOverdue),
            const SizedBox(height: 11),
            Row(
              children: [
                Icon(
                  bag.status == LaundryStatus.collected
                      ? PhosphorIconsRegular.calendarCheck
                      : isOverdue
                          ? PhosphorIconsRegular.warningCircle
                          : PhosphorIconsRegular.calendarBlank,
                  size: 14,
                  color: isOverdue
                      ? colors.overdue
                      : scheme.onSurfaceVariant,
                ),
                const SizedBox(width: 5),
                Expanded(
                  child: Text(
                    LaundryFormatters.relativeDueLabel(bag, now),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: theme.textTheme.bodySmall?.copyWith(
                      fontWeight:
                          isOverdue ? FontWeight.w700 : FontWeight.w500,
                      color: isOverdue
                          ? colors.overdue
                          : scheme.onSurfaceVariant,
                    ),
                  ),
                ),
                if (onAdvanceStatus != null && nextStatus != null)
                  PressScale(
                    onTap: onAdvanceStatus,
                    pressedScale: 0.93,
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 11,
                        vertical: 6,
                      ),
                      decoration: BoxDecoration(
                        color: colors
                            .forStatus(nextStatus)
                            .withValues(alpha: 0.14),
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text(
                            bag.status.nextActionLabel,
                            style: TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.w700,
                              color: colors.forStatus(nextStatus),
                            ),
                          ),
                          const SizedBox(width: 4),
                          Icon(
                            PhosphorIconsBold.arrowRight,
                            size: 12,
                            color: colors.forStatus(nextStatus),
                          ),
                        ],
                      ),
                    ),
                  )
                else if (onDuplicate != null)
                  PressScale(
                    onTap: onDuplicate,
                    pressedScale: 0.93,
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 11,
                        vertical: 6,
                      ),
                      decoration: BoxDecoration(
                        color: scheme.primaryContainer.withValues(alpha: 0.65),
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(
                            PhosphorIconsRegular.copy,
                            size: 13,
                            color: scheme.primary,
                          ),
                          const SizedBox(width: 5),
                          Text(
                            'Re-wash',
                            style: TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.w700,
                              color: scheme.primary,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
              ],
            ),
          ],
        ),
      ),
      ),
    );
  }
}

class _MetaItem extends StatelessWidget {
  const _MetaItem({required this.icon, required this.label});
  final IconData icon;
  final String label;

  @override
  Widget build(BuildContext context) {
    final color = Theme.of(context).colorScheme.onSurfaceVariant;
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(icon, size: 13, color: color),
        const SizedBox(width: 4),
        Flexible(
          child: Text(
            label,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(
              fontSize: 12.5,
              fontWeight: FontWeight.w500,
              color: color,
            ),
          ),
        ),
      ],
    );
  }
}
