import 'package:material_ui/material_ui.dart';
import '../core/formatters.dart';
import '../core/motion.dart';
import '../core/stats_calculator.dart';

/// Animated monthly spend bar chart built with [CustomPainter].
class MonthlySpendBarChart extends StatefulWidget {
  const MonthlySpendBarChart({
    super.key,
    required this.series,
    required this.currencySymbol,
  });

  final List<MonthlySpendPoint> series;
  final String currencySymbol;

  @override
  State<MonthlySpendBarChart> createState() => _MonthlySpendBarChartState();
}

class _MonthlySpendBarChartState extends State<MonthlySpendBarChart> {
  int? _selectedIndex;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    if (widget.series.isEmpty) {
      return const SizedBox.shrink();
    }

    final maxVal = widget.series.fold<double>(
      0.0,
      (prev, p) => p.totalSpend > prev ? p.totalSpend : prev,
    );
    final selected = (_selectedIndex != null &&
            _selectedIndex! >= 0 &&
            _selectedIndex! < widget.series.length)
        ? widget.series[_selectedIndex!]
        : null;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        AnimatedSwitcher(
          duration: Motion.of(context, Motion.fast),
          child: selected != null
              ? Row(
                  key: ValueKey('sel-${selected.month.toIso8601String()}'),
                  children: [
                    Expanded(
                      child: Text(
                        LaundryFormatters.monthYear(selected.month),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: theme.textTheme.labelLarge?.copyWith(
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Text(
                      '${LaundryFormatters.currency(selected.totalSpend, widget.currencySymbol)} · ${LaundryFormatters.bagCount(selected.bagCount)}',
                      style: theme.textTheme.labelLarge?.copyWith(
                        color: scheme.primary,
                        fontWeight: FontWeight.w700,
                        fontFeatures: const [FontFeature.tabularFigures()],
                      ),
                    ),
                  ],
                )
              : Row(
                  key: const ValueKey('hint'),
                  children: [
                    Expanded(
                      child: Text(
                        'Tap a bar for monthly breakdown',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: theme.textTheme.bodySmall?.copyWith(
                          color: scheme.onSurfaceVariant,
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Text(
                      'Peak ${LaundryFormatters.currency(maxVal, widget.currencySymbol)}',
                      style: theme.textTheme.labelSmall?.copyWith(
                        color: scheme.onSurfaceVariant,
                        fontFeatures: const [FontFeature.tabularFigures()],
                      ),
                    ),
                  ],
                ),
        ),
        const SizedBox(height: 14),
        SizedBox(
          height: 170,
          child: TweenAnimationBuilder<double>(
            tween: Tween<double>(begin: 0, end: 1),
            duration: Motion.of(context, Motion.chart),
            curve: Motion.easeOut,
            builder: (context, progress, _) {
              return Row(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  for (var i = 0; i < widget.series.length; i++)
                    Expanded(
                      child: _ChartBarColumn(
                        point: widget.series[i],
                        maxVal: maxVal,
                        progress: progress,
                        isSelected: _selectedIndex == i,
                        isCurrentMonth: i == widget.series.length - 1,
                        onTap: () => setState(() {
                          _selectedIndex = _selectedIndex == i ? null : i;
                        }),
                      ),
                    ),
                ],
              );
            },
          ),
        ),
      ],
    );
  }
}

class _ChartBarColumn extends StatelessWidget {
  const _ChartBarColumn({
    required this.point,
    required this.maxVal,
    required this.progress,
    required this.isSelected,
    required this.isCurrentMonth,
    required this.onTap,
  });

  final MonthlySpendPoint point;
  final double maxVal;
  final double progress;
  final bool isSelected;
  final bool isCurrentMonth;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final ratio = maxVal <= 0 ? 0.0 : (point.totalSpend / maxVal).clamp(0.0, 1.0);
    final barColor = isSelected
        ? scheme.primary
        : isCurrentMonth
            ? scheme.primary.withValues(alpha: 0.85)
            : scheme.primary.withValues(alpha: 0.35);

    return Semantics(
      button: true,
      selected: isSelected,
      label:
          '${LaundryFormatters.monthYear(point.month)}: ${LaundryFormatters.bagCount(point.bagCount)}',
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 5),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.end,
            children: [
              Expanded(
                child: CustomPaint(
                  painter: _RoundedBarPainter(
                    fraction: ratio * progress,
                    barColor: barColor,
                    trackColor: scheme.surfaceContainerHigh,
                    showHighlight: isSelected,
                    highlightColor: scheme.primary,
                  ),
                  child: const SizedBox.expand(),
                ),
              ),
              const SizedBox(height: 8),
              Text(
                LaundryFormatters.shortMonth(point.month),
                style: TextStyle(
                  fontSize: 11,
                  fontWeight: isSelected || isCurrentMonth
                      ? FontWeight.w700
                      : FontWeight.w500,
                  color: isSelected || isCurrentMonth
                      ? scheme.onSurface
                      : scheme.onSurfaceVariant,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _RoundedBarPainter extends CustomPainter {
  const _RoundedBarPainter({
    required this.fraction,
    required this.barColor,
    required this.trackColor,
    required this.showHighlight,
    required this.highlightColor,
  });

  final double fraction;
  final Color barColor;
  final Color trackColor;
  final bool showHighlight;
  final Color highlightColor;

  @override
  void paint(Canvas canvas, Size size) {
    final barWidth = (size.width * 0.68).clamp(14.0, 34.0);
    final left = (size.width - barWidth) / 2;
    final radius = Radius.circular(barWidth * 0.35);

    final trackRect = RRect.fromRectAndRadius(
      Rect.fromLTWH(left, 0, barWidth, size.height),
      radius,
    );
    canvas.drawRRect(trackRect, Paint()..color = trackColor);

    final minVisibleHeight = fraction > 0 ? 6.0 : 0.0;
    final barHeight = (size.height * fraction)
        .clamp(minVisibleHeight, size.height);
    if (barHeight > 0) {
      final top = size.height - barHeight;
      final fillRect = RRect.fromRectAndRadius(
        Rect.fromLTWH(left, top, barWidth, barHeight),
        radius,
      );
      canvas.drawRRect(fillRect, Paint()..color = barColor);
      if (showHighlight) {
        canvas.drawRRect(
          fillRect,
          Paint()
            ..color = highlightColor
            ..style = PaintingStyle.stroke
            ..strokeWidth = 1.5,
        );
      }
    }
  }

  @override
  bool shouldRepaint(covariant _RoundedBarPainter old) {
    return old.fraction != fraction ||
        old.barColor != barColor ||
        old.trackColor != trackColor ||
        old.showHighlight != showHighlight;
  }
}
