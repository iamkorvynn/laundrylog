import 'package:flutter_animate/flutter_animate.dart';
import 'package:material_ui/material_ui.dart';
import '../core/formatters.dart';
import '../core/motion.dart';
import '../core/phosphor_icons.dart';
import '../models/laundry_bag.dart';
import '../models/laundry_catalog.dart';
import '../models/laundry_status.dart';
import '../state/app_controller.dart';
import '../theme/app_theme.dart';
import '../widgets/color_swatch.dart';
import '../widgets/confirm_dialog.dart';
import '../widgets/feedback_banner.dart';
import '../widgets/status_badge.dart';
import '../widgets/status_pipeline.dart';
import 'bag_form_screen.dart';

/// Detailed view for a single laundry bag with interactive pipeline controls.
class BagDetailScreen extends StatelessWidget {
  const BagDetailScreen({
    super.key,
    required this.controller,
    required this.bagId,
  });

  final AppController controller;
  final int bagId;

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: controller,
      builder: (context, _) {
        final bag = controller.bagById(bagId);
        if (bag == null) {
          return Scaffold(
            appBar: AppBar(title: const Text('Bag details')),
            body: const Center(child: Text('This bag is no longer available.')),
          );
        }

        final theme = Theme.of(context);
        final scheme = theme.colorScheme;
        final colors = LaundryColors.of(context);
        final now = controller.now;
        final isOverdue = bag.isOverdueAt(now);
        final symbol = controller.settings.currencySymbol;
        final nextStatus = bag.status.next;

        return Scaffold(
          appBar: AppBar(
            title: Text(bag.bagCode),
            actions: [
              IconButton(
                tooltip: 'Duplicate for next wash',
                icon: const Icon(PhosphorIconsRegular.copy, size: 20),
                onPressed: () async {
                  final copy = await controller.duplicateBag(bag);
                  if (!context.mounted) return;
                  showFeedbackSnackBar(
                    context,
                    message: 'Created repeat bag ${copy.bagCode}',
                  );
                },
              ),
              IconButton(
                tooltip: 'Edit bag',
                icon: const Icon(PhosphorIconsRegular.pencilSimple, size: 20),
                onPressed: () async {
                  final updated = await Navigator.of(context).push<LaundryBag>(
                    LaundryPageRoute(
                      fullscreenDialog: true,
                      builder: (_) => BagFormScreen(
                        controller: controller,
                        existing: bag,
                      ),
                    ),
                  );
                  if (!context.mounted || updated == null) return;
                  showFeedbackSnackBar(context, message: 'Bag updated');
                },
              ),
              IconButton(
                tooltip: 'Delete bag',
                icon: Icon(
                  PhosphorIconsRegular.trash,
                  size: 20,
                  color: scheme.error,
                ),
                onPressed: () async {
                  final ok = await showConfirmDialog(
                    context,
                    title: 'Delete bag?',
                    message:
                        'Remove "${bag.title}" (${bag.bagCode}) from LaundryLog?',
                    confirmLabel: 'Delete',
                  );
                  if (!ok || !context.mounted) return;
                  final snapshot = await controller.deleteBag(bagId);
                  if (!context.mounted) return;
                  Navigator.of(context).pop();
                  if (snapshot != null) {
                    showFeedbackSnackBar(
                      context,
                      message: 'Deleted ${snapshot.bagCode}',
                      actionLabel: 'Undo',
                      onAction: () => controller.restoreBag(snapshot),
                      duration: const Duration(seconds: 5),
                    );
                  }
                },
              ),
            ],
          ),
          body: ListView(
            padding: const EdgeInsets.fromLTRB(16, 6, 16, 40),
            children: [
              if (isOverdue)
                _animateSection(
                  context,
                  0,
                  Container(
                    margin: const EdgeInsets.only(bottom: 12),
                    padding: const EdgeInsets.all(13),
                    decoration: BoxDecoration(
                      color: colors.overdue.withValues(alpha: 0.12),
                      borderRadius: BorderRadius.circular(14),
                      border: Border.all(
                        color: colors.overdue.withValues(alpha: 0.38),
                      ),
                    ),
                    child: Row(
                      children: [
                        Icon(
                          PhosphorIconsFill.warningCircle,
                          color: colors.overdue,
                          size: 20,
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: Text(
                            '${LaundryFormatters.relativeDueLabel(bag, now)} · Expected back ${LaundryFormatters.fullDate(bag.expectedReturnDate)}',
                            style: TextStyle(
                              fontSize: 13,
                              fontWeight: FontWeight.w700,
                              color: colors.overdue,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              _animateSection(
                context,
                1,
                Card(
                child: Padding(
                  padding: const EdgeInsets.all(18),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          StatusBadge(status: bag.status),
                          const Spacer(),
                          if (bag.cost > 0)
                            Text(
                              LaundryFormatters.currency(bag.cost, symbol),
                              style: theme.textTheme.titleLarge?.copyWith(
                                fontWeight: FontWeight.w800,
                                fontFeatures: const [
                                  FontFeature.tabularFigures(),
                                ],
                              ),
                            ),
                        ],
                      ),
                      const SizedBox(height: 12),
                      Text(
                        bag.title,
                        style: theme.textTheme.headlineSmall?.copyWith(
                          fontWeight: FontWeight.w800,
                          letterSpacing: -0.4,
                        ),
                      ),
                      if (bag.vendorName != null &&
                          bag.vendorName!.isNotEmpty) ...[
                        const SizedBox(height: 4),
                        Row(
                          children: [
                            Icon(
                              PhosphorIconsRegular.storefront,
                              size: 15,
                              color: scheme.onSurfaceVariant,
                            ),
                            const SizedBox(width: 6),
                            Text(
                              bag.vendorName!,
                              style: theme.textTheme.bodyMedium?.copyWith(
                                color: scheme.onSurfaceVariant,
                              ),
                            ),
                          ],
                        ),
                      ],
                      const SizedBox(height: 18),
                      StatusPipelineStepper(
                        currentStatus: bag.status,
                        isOverdue: isOverdue,
                        onSelectStatus: (status) async {
                          if (status == bag.status) return;
                          await controller.setBagStatus(bagId, status);
                          if (!context.mounted) return;
                          showFeedbackSnackBar(
                            context,
                            message: 'Moved to ${status.label}',
                          );
                        },
                      ),
                      if (nextStatus != null) ...[
                        const SizedBox(height: 16),
                        SizedBox(
                          width: double.infinity,
                          child: FilledButton.icon(
                            onPressed: () async {
                              await controller.advanceBagStatus(bagId);
                              if (!context.mounted) return;
                              showFeedbackSnackBar(
                                context,
                                message: 'Moved to ${nextStatus.label}',
                              );
                            },
                            icon: Icon(nextStatus.filledIcon, size: 18),
                            label: Text(bag.status.nextActionLabel),
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
              ),
              ),
              const SizedBox(height: 14),
              _animateSection(
                context,
                2,
                Card(
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      children: [
                        _DetailInfoRow(
                        icon: PhosphorIconsRegular.calendarBlank,
                        label: 'Dropped off',
                        value: LaundryFormatters.fullDate(bag.dropOffDate),
                      ),
                      const Divider(height: 22),
                      _DetailInfoRow(
                        icon: PhosphorIconsRegular.calendarCheck,
                        label: 'Expected return',
                        value:
                            LaundryFormatters.fullDate(bag.expectedReturnDate),
                      ),
                      if (bag.collectedDate != null) ...[
                        const Divider(height: 22),
                        _DetailInfoRow(
                          icon: PhosphorIconsFill.checkCircle,
                          label: 'Collected on',
                          value: LaundryFormatters.fullDate(bag.collectedDate!),
                        ),
                      ],
                      const Divider(height: 22),
                      _DetailInfoRow(
                        icon: PhosphorIconsRegular.clock,
                        label: bag.status == LaundryStatus.collected
                            ? 'Turnaround'
                            : 'Days elapsed',
                        value: bag.status == LaundryStatus.collected
                            ? LaundryFormatters.turnaround(bag.turnaroundDays)
                            : '${bag.elapsedDaysAt(now)}d',
                      ),
                      const Divider(height: 22),
                      _DetailInfoRow(
                        icon: bag.reminderEnabled
                            ? PhosphorIconsFill.bellRinging
                            : PhosphorIconsRegular.bellSlash,
                        label: 'Pickup reminder',
                        value: bag.reminderEnabled && bag.reminderTime != null
                            ? LaundryFormatters.dateTime(bag.reminderTime!)
                            : 'Off',
                      ),
                    ],
                  ),
                ),
              ),
              ),
              const SizedBox(height: 14),
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Icon(
                            PhosphorIconsFill.tShirt,
                            size: 18,
                            color: scheme.primary,
                          ),
                          const SizedBox(width: 8),
                          Text(
                            'Items',
                            style: theme.textTheme.titleMedium?.copyWith(
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                          const Spacer(),
                          Text(
                            LaundryFormatters.itemCount(bag.totalItemCount),
                            style: theme.textTheme.labelLarge?.copyWith(
                              color: scheme.primary,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 12),
                      if (bag.items.isEmpty)
                        Text(
                          'No individual garments recorded for this bag.',
                          style: theme.textTheme.bodyMedium?.copyWith(
                            color: scheme.onSurfaceVariant,
                          ),
                        )
                      else
                        for (final item in bag.items)
                          Padding(
                            padding: const EdgeInsets.only(bottom: 10),
                            child: Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 12,
                                vertical: 10,
                              ),
                              decoration: BoxDecoration(
                                color: colors.subtleSurface,
                                borderRadius: BorderRadius.circular(12),
                              ),
                              child: Row(
                                children: [
                                  Icon(
                                    GarmentTypeCatalog.iconFor(item.itemType),
                                    size: 19,
                                    color: scheme.primary,
                                  ),
                                  const SizedBox(width: 10),
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        Text(
                                          item.itemType,
                                          style: const TextStyle(
                                            fontWeight: FontWeight.w700,
                                          ),
                                        ),
                                        Row(
                                          children: [
                                            ColorSwatchDot(
                                              colorName: item.color,
                                              size: 10,
                                            ),
                                            const SizedBox(width: 5),
                                            Text(
                                              item.color,
                                              style: TextStyle(
                                                fontSize: 12,
                                                color: scheme.onSurfaceVariant,
                                              ),
                                            ),
                                            if (item.notes != null)
                                              Text(
                                                ' · ${item.notes}',
                                                style: TextStyle(
                                                  fontSize: 12,
                                                  color:
                                                      scheme.onSurfaceVariant,
                                                ),
                                              ),
                                          ],
                                        ),
                                      ],
                                    ),
                                  ),
                                  Text(
                                    '×${item.count}',
                                    style: TextStyle(
                                      fontSize: 15,
                                      fontWeight: FontWeight.w800,
                                      color: scheme.onSurface,
                                      fontFeatures: const [
                                        FontFeature.tabularFigures(),
                                      ],
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                      if (bag.cost > 0 && bag.totalItemCount > 0) ...[
                        const Divider(height: 18),
                        Row(
                          children: [
                            Text(
                              'Average cost per item',
                              style: theme.textTheme.bodySmall?.copyWith(
                                color: scheme.onSurfaceVariant,
                              ),
                            ),
                            const Spacer(),
                            Text(
                              LaundryFormatters.currency(
                                bag.costPerItem,
                                symbol,
                                forceDecimals: true,
                              ),
                              style: theme.textTheme.labelLarge?.copyWith(
                                fontWeight: FontWeight.w700,
                                fontFeatures: const [
                                  FontFeature.tabularFigures(),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ],
                    ],
                  ),
                ),
              ),
              if (bag.notes != null && bag.notes!.isNotEmpty) ...[
                const SizedBox(height: 14),
                Card(
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Icon(
                              PhosphorIconsRegular.note,
                              size: 17,
                              color: scheme.primary,
                            ),
                            const SizedBox(width: 7),
                            Text(
                              'Notes',
                              style: theme.textTheme.titleSmall?.copyWith(
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 8),
                        Text(bag.notes!, style: theme.textTheme.bodyMedium),
                      ],
                    ),
                  ),
                ),
              ],
              if (bag.history.isNotEmpty) ...[
                const SizedBox(height: 14),
                Card(
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Icon(
                              PhosphorIconsRegular.clockCounterClockwise,
                              size: 17,
                              color: scheme.primary,
                            ),
                            const SizedBox(width: 7),
                            Text(
                              'Timeline',
                              style: theme.textTheme.titleSmall?.copyWith(
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 12),
                        for (final entry in bag.history.reversed)
                          Padding(
                            padding: const EdgeInsets.only(bottom: 10),
                            child: Row(
                              children: [
                                Container(
                                  width: 8,
                                  height: 8,
                                  decoration: BoxDecoration(
                                    shape: BoxShape.circle,
                                    color: colors.forStatus(entry.toStatus),
                                  ),
                                ),
                                const SizedBox(width: 10),
                                Expanded(
                                  child: Text(
                                    entry.description,
                                    style: const TextStyle(
                                      fontSize: 13.5,
                                      fontWeight: FontWeight.w600,
                                    ),
                                  ),
                                ),
                                Text(
                                  LaundryFormatters.dateTime(entry.changedAt),
                                  style: theme.textTheme.labelSmall?.copyWith(
                                    color: scheme.onSurfaceVariant,
                                    fontFeatures: const [
                                      FontFeature.tabularFigures(),
                                    ],
                                  ),
                                ),
                              ],
                            ),
                          ),
                      ],
                    ),
                  ),
                ),
              ],
            ],
          ),
        );
      },
    );
  }
  Widget _animateSection(BuildContext context, int index, Widget child) {
    if (Motion.isReduced(context)) return child;
    final delayMs = (index * 50).clamp(0, 200);
    return child
        .animate()
        .fadeIn(delay: Duration(milliseconds: delayMs), duration: Motion.standard)
        .slideY(
          begin: 0.04,
          end: 0,
          delay: Duration(milliseconds: delayMs),
          duration: Motion.standard,
          curve: Motion.easeOut,
        );
  }
}

class _DetailInfoRow extends StatelessWidget {
  const _DetailInfoRow({
    required this.icon,
    required this.label,
    required this.value,
  });

  final IconData icon;
  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Row(
      children: [
        Icon(icon, size: 17, color: scheme.onSurfaceVariant),
        const SizedBox(width: 10),
        Text(
          label,
          style: TextStyle(
            fontSize: 13.5,
            color: scheme.onSurfaceVariant,
            fontWeight: FontWeight.w500,
          ),
        ),
        const Spacer(),
        Text(
          value,
          style: const TextStyle(
            fontSize: 13.5,
            fontWeight: FontWeight.w700,
            fontFeatures: [FontFeature.tabularFigures()],
          ),
        ),
      ],
    );
  }
}
