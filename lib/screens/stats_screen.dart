import 'package:flutter_animate/flutter_animate.dart';
import 'package:material_ui/material_ui.dart';
import '../core/formatters.dart';
import '../core/motion.dart';
import '../core/phosphor_icons.dart';
import '../core/stats_calculator.dart';
import '../models/laundry_status.dart';
import '../state/app_controller.dart';
import '../theme/app_theme.dart';
import '../widgets/animated_counters.dart';
import '../widgets/color_swatch.dart';
import '../widgets/empty_state.dart';
import '../widgets/spend_bar_chart.dart';
import '../widgets/status_donut_chart.dart';

/// Analytics screen featuring animated counters, spend chart, and garment breakdowns.
class StatsScreen extends StatelessWidget {
  const StatsScreen({
    super.key,
    required this.controller,
  });

  final AppController controller;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final colors = LaundryColors.of(context);
    final stats = controller.stats;
    final symbol = controller.settings.currencySymbol;

    return Scaffold(
      appBar: AppBar(title: const Text('Stats')),
      body: stats.isEmpty
          ? const AnimatedEmptyState(
              icon: PhosphorIconsRegular.chartBar,
              title: 'No stats yet',
              subtitle:
                  'Add and collect laundry bags to unlock your monthly spend chart, turnaround speed, and garment insights.',
            )
          : ListView(
              padding: const EdgeInsets.fromLTRB(16, 4, 16, 96),
              children: [
                _buildAnimatedSection(
                  context,
                  0,
                  GridView.count(
                    crossAxisCount: 2,
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    mainAxisSpacing: 10,
                    crossAxisSpacing: 10,
                    childAspectRatio: 1.55,
                    children: [
                      _StatTile(
                        label: 'Bags this month',
                        icon: PhosphorIconsFill.basket,
                        color: scheme.primary,
                        valueWidget: AnimatedIntCounter(
                          value: stats.bagsThisMonth,
                          style: theme.textTheme.headlineSmall?.copyWith(
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                        footnote: _deltaLabel(
                          stats.bagsMonthDelta,
                          'vs last month',
                        ),
                      ),
                      _StatTile(
                        label: 'Avg turnaround',
                        icon: PhosphorIconsFill.clock,
                        color: colors.washing,
                        valueWidget: AnimatedDecimalCounter(
                          value: stats.avgTurnaroundDays,
                          suffix: 'd',
                          style: theme.textTheme.headlineSmall?.copyWith(
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                        footnote: stats.collectedCount == 0
                            ? 'Collect a bag'
                            : '${stats.collectedCount} completed',
                      ),
                      _StatTile(
                        label: 'Spend this month',
                        icon: PhosphorIconsFill.wallet,
                        color: colors.ready,
                        valueWidget: AnimatedCurrencyCounter(
                          value: stats.spendThisMonth,
                          symbol: symbol,
                          style: theme.textTheme.headlineSmall?.copyWith(
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                        footnote:
                            'Total ${LaundryFormatters.currency(stats.totalSpend, symbol)}',
                      ),
                      _StatTile(
                        label: 'Garments logged',
                        icon: PhosphorIconsFill.tShirt,
                        color: colors.queued,
                        valueWidget: AnimatedIntCounter(
                          value: stats.totalItems,
                          style: theme.textTheme.headlineSmall?.copyWith(
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                        footnote:
                            'Avg ${LaundryFormatters.currency(stats.avgCostPerBag, symbol)} / bag',
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 14),
                _buildAnimatedSection(
                  context,
                  1,
                  Card(
                    child: Padding(
                      padding: const EdgeInsets.all(16),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              Icon(
                                PhosphorIconsFill.chartBar,
                                size: 18,
                                color: scheme.primary,
                              ),
                              const SizedBox(width: 8),
                              Expanded(
                                child: Text(
                                  'Monthly spend',
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: theme.textTheme.titleMedium?.copyWith(
                                    fontWeight: FontWeight.w700,
                                  ),
                                ),
                              ),
                              const SizedBox(width: 8),
                              Text(
                                'Last 6 months',
                                style: theme.textTheme.labelSmall?.copyWith(
                                  color: scheme.onSurfaceVariant,
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 12),
                          MonthlySpendBarChart(
                            series: stats.monthlySpendSeries,
                            currencySymbol: symbol,
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 14),
                _buildAnimatedSection(
                  context,
                  2,
                  Card(
                    child: Padding(
                      padding: const EdgeInsets.all(16),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              Icon(
                                PhosphorIconsFill.chartPieSlice,
                                size: 18,
                                color: scheme.primary,
                              ),
                              const SizedBox(width: 8),
                              Text(
                                'Pipeline breakdown',
                                style: theme.textTheme.titleMedium?.copyWith(
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 16),
                          Row(
                            children: [
                              StatusDonutChart(
                                counts: {
                                  for (final s in LaundryStatus.values)
                                    s: stats.countForStatus(s),
                                },
                              ),
                              const SizedBox(width: 18),
                              Expanded(
                                child: Column(
                                  children: [
                                    for (final status in LaundryStatus.values)
                                      Padding(
                                        padding:
                                            const EdgeInsets.only(bottom: 10),
                                        child: _StatusBreakdownRow(
                                          status: status,
                                          count: stats.countForStatus(status),
                                          total: stats.totalBags,
                                        ),
                                      ),
                                  ],
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
                if (stats.topItemTypes.isNotEmpty) ...[
                  const SizedBox(height: 14),
                  _buildAnimatedSection(
                    context,
                    3,
                    _BreakdownCard(
                      title: 'Most washed items',
                      icon: PhosphorIconsFill.tShirt,
                      entries: stats.topItemTypes,
                      barColor: scheme.primary,
                    ),
                  ),
                ],
                if (stats.topColors.isNotEmpty) ...[
                  const SizedBox(height: 14),
                  _buildAnimatedSection(
                    context,
                    4,
                    _BreakdownCard(
                      title: 'Top garment colours',
                      icon: PhosphorIconsFill.palette,
                      entries: stats.topColors,
                      barColor: colors.washing,
                      showColorDot: true,
                    ),
                  ),
                ],
                const SizedBox(height: 14),
                _buildAnimatedSection(
                  context,
                  5,
                  Card(
                    child: Padding(
                      padding: const EdgeInsets.all(16),
                      child: Row(
                        children: [
                          Expanded(
                            child: _MiniCostMetric(
                              label: 'Cost per bag',
                              value: LaundryFormatters.currency(
                                stats.avgCostPerBag,
                                symbol,
                              ),
                            ),
                          ),
                          Container(
                            width: 1,
                            height: 36,
                            color: colors.cardBorder,
                          ),
                          Expanded(
                            child: _MiniCostMetric(
                              label: 'Cost per item',
                              value: LaundryFormatters.currency(
                                stats.avgCostPerItem,
                                symbol,
                                forceDecimals: true,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ],
            ),
    );
  }

  Widget _buildAnimatedSection(
    BuildContext context,
    int index,
    Widget child,
  ) {
    if (Motion.isReduced(context)) return child;
    final delayMs = (index * 55).clamp(0, 260);
    return child
        .animate()
        .fadeIn(delay: Duration(milliseconds: delayMs), duration: Motion.standard)
        .slideY(
          begin: 0.05,
          end: 0,
          delay: Duration(milliseconds: delayMs),
          duration: Motion.standard,
          curve: Motion.easeOut,
        );
  }

  String _deltaLabel(int delta, String suffix) {
    if (delta == 0) return 'Same $suffix';
    if (delta > 0) return '+$delta $suffix';
    return '$delta $suffix';
  }
}

class _StatTile extends StatelessWidget {
  const _StatTile({
    required this.label,
    required this.icon,
    required this.color,
    required this.valueWidget,
    required this.footnote,
  });

  final String label;
  final IconData icon;
  final Color color;
  final Widget valueWidget;
  final String footnote;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    return Semantics(
      container: true,
      child: Card(
        child: Padding(
          padding: const EdgeInsets.all(13),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Row(
                children: [
                  Icon(icon, size: 15, color: color),
                  const SizedBox(width: 6),
                  Expanded(
                    child: Text(
                      label,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: theme.textTheme.labelSmall?.copyWith(
                        color: scheme.onSurfaceVariant,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ],
              ),
              FittedBox(
                fit: BoxFit.scaleDown,
                alignment: Alignment.centerLeft,
                child: valueWidget,
              ),
              Text(
                footnote,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: theme.textTheme.labelSmall?.copyWith(
                  color: scheme.onSurfaceVariant,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _StatusBreakdownRow extends StatelessWidget {
  const _StatusBreakdownRow({
    required this.status,
    required this.count,
    required this.total,
  });

  final LaundryStatus status;
  final int count;
  final int total;

  @override
  Widget build(BuildContext context) {
    final color = LaundryColors.of(context).forStatus(status);
    final ratio = total <= 0 ? 0.0 : count / total;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Container(
              width: 8,
              height: 8,
              decoration: BoxDecoration(shape: BoxShape.circle, color: color),
            ),
            const SizedBox(width: 6),
            Text(
              status.label,
              style: const TextStyle(fontSize: 12.5, fontWeight: FontWeight.w600),
            ),
            const Spacer(),
            Text(
              '$count',
              style: const TextStyle(
                fontSize: 12.5,
                fontWeight: FontWeight.w700,
                fontFeatures: [FontFeature.tabularFigures()],
              ),
            ),
          ],
        ),
        const SizedBox(height: 4),
        AnimatedProgressBar(value: ratio, color: color, height: 6),
      ],
    );
  }
}

class _BreakdownCard extends StatelessWidget {
  const _BreakdownCard({
    required this.title,
    required this.icon,
    required this.entries,
    required this.barColor,
    this.showColorDot = false,
  });

  final String title;
  final IconData icon;
  final List<CategoryCount> entries;
  final Color barColor;
  final bool showColorDot;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final maxCount = entries.fold<int>(0, (m, e) => e.count > m ? e.count : m);

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(icon, size: 18, color: scheme.primary),
                const SizedBox(width: 8),
                Text(
                  title,
                  style: theme.textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 14),
            for (final entry in entries)
              Padding(
                padding: const EdgeInsets.only(bottom: 11),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        if (showColorDot) ...[
                          ColorSwatchDot(colorName: entry.label, size: 12),
                          const SizedBox(width: 8),
                        ],
                        Text(
                          entry.label,
                          style: const TextStyle(
                            fontSize: 13.5,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        const Spacer(),
                        Text(
                          '${entry.count}',
                          style: TextStyle(
                            fontSize: 13,
                            fontWeight: FontWeight.w700,
                            color: scheme.onSurfaceVariant,
                            fontFeatures: const [FontFeature.tabularFigures()],
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 5),
                    AnimatedProgressBar(
                      value: maxCount <= 0 ? 0 : entry.count / maxCount,
                      color: barColor,
                      height: 7,
                    ),
                  ],
                ),
              ),
          ],
        ),
      ),
    );
  }
}

class _MiniCostMetric extends StatelessWidget {
  const _MiniCostMetric({required this.label, required this.value});
  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Column(
      children: [
        Text(
          label,
          style: theme.textTheme.labelMedium?.copyWith(
            color: theme.colorScheme.onSurfaceVariant,
          ),
        ),
        const SizedBox(height: 4),
        Text(
          value,
          style: theme.textTheme.titleLarge?.copyWith(
            fontWeight: FontWeight.w800,
            fontFeatures: const [FontFeature.tabularFigures()],
          ),
        ),
      ],
    );
  }
}
