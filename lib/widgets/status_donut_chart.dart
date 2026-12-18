import 'dart:math' as math;
import 'package:material_ui/material_ui.dart';
import '../core/motion.dart';
import '../models/laundry_status.dart';
import '../theme/app_theme.dart';

/// Animated donut ring showing the distribution of bags across pipeline stages.
class StatusDonutChart extends StatelessWidget {
  const StatusDonutChart({
    super.key,
    required this.counts,
    this.size = 132,
    this.strokeWidth = 14,
  });

  final Map<LaundryStatus, int> counts;
  final double size;
  final double strokeWidth;

  @override
  Widget build(BuildContext context) {
    final total = counts.values.fold<int>(0, (sum, v) => sum + v);
    final colors = LaundryColors.of(context);
    final scheme = Theme.of(context).colorScheme;

    final segments = [
      for (final status in LaundryStatus.values)
        _DonutSegment(
          value: (counts[status] ?? 0).toDouble(),
          color: colors.forStatus(status),
        ),
    ];

    return Semantics(
      label:
          'Pipeline breakdown: $total total ${total == 1 ? 'bag' : 'bags'}',
      child: SizedBox(
        width: size,
        height: size,
        child: TweenAnimationBuilder<double>(
          tween: Tween<double>(begin: 0, end: 1),
          duration: Motion.of(context, Motion.chart),
          curve: Motion.easeOut,
          builder: (context, progress, child) {
            return CustomPaint(
              painter: _DonutPainter(
                segments: segments,
                total: total.toDouble(),
                progress: progress,
                strokeWidth: strokeWidth,
                trackColor: scheme.surfaceContainerHigh,
              ),
              child: child,
            );
          },
          child: Center(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  '$total',
                  style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                        fontWeight: FontWeight.w800,
                        fontFeatures: const [FontFeature.tabularFigures()],
                      ),
                ),
                Text(
                  total == 1 ? 'bag' : 'bags',
                  style: Theme.of(context).textTheme.labelSmall?.copyWith(
                        color: scheme.onSurfaceVariant,
                      ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _DonutSegment {
  const _DonutSegment({required this.value, required this.color});
  final double value;
  final Color color;
}

class _DonutPainter extends CustomPainter {
  const _DonutPainter({
    required this.segments,
    required this.total,
    required this.progress,
    required this.strokeWidth,
    required this.trackColor,
  });

  final List<_DonutSegment> segments;
  final double total;
  final double progress;
  final double strokeWidth;
  final Color trackColor;

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final radius = (math.min(size.width, size.height) - strokeWidth) / 2;
    final rect = Rect.fromCircle(center: center, radius: radius);

    final trackPaint = Paint()
      ..color = trackColor
      ..style = PaintingStyle.stroke
      ..strokeWidth = strokeWidth;
    canvas.drawArc(rect, 0, math.pi * 2, false, trackPaint);

    if (total <= 0) return;

    var startAngle = -math.pi / 2;
    final fullSweep = math.pi * 2 * progress;
    for (final seg in segments) {
      if (seg.value <= 0) continue;
      final sweep = (seg.value / total) * fullSweep;
      final paint = Paint()
        ..color = seg.color
        ..style = PaintingStyle.stroke
        ..strokeWidth = strokeWidth
        ..strokeCap = StrokeCap.butt;
      canvas.drawArc(rect, startAngle, sweep, false, paint);
      startAngle += sweep;
    }
  }

  @override
  bool shouldRepaint(covariant _DonutPainter old) {
    return old.progress != progress ||
        old.total != total ||
        old.trackColor != trackColor;
  }
}
