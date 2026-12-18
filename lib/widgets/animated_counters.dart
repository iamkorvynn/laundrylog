import 'package:material_ui/material_ui.dart';
import '../core/formatters.dart';
import '../core/motion.dart';

/// Animates an integer counter smoothly to [value] using tabular figures.
class AnimatedIntCounter extends StatelessWidget {
  const AnimatedIntCounter({
    super.key,
    required this.value,
    this.style,
    this.suffix = '',
    this.prefix = '',
    this.duration = Motion.emphasized,
  });

  final int value;
  final TextStyle? style;
  final String prefix;
  final String suffix;
  final Duration duration;

  @override
  Widget build(BuildContext context) {
    final effectiveStyle = (style ?? Theme.of(context).textTheme.headlineSmall)
        ?.copyWith(fontFeatures: const [FontFeature.tabularFigures()]);
    return TweenAnimationBuilder<double>(
      tween: Tween<double>(end: value.toDouble()),
      duration: Motion.of(context, duration),
      curve: Motion.easeOut,
      builder: (context, animated, _) {
        return Text('$prefix${animated.round()}$suffix', style: effectiveStyle);
      },
    );
  }
}

/// Animates a formatted currency figure smoothly to [value].
class AnimatedCurrencyCounter extends StatelessWidget {
  const AnimatedCurrencyCounter({
    super.key,
    required this.value,
    required this.symbol,
    this.style,
    this.forceDecimals = false,
    this.duration = Motion.chart,
  });

  final double value;
  final String symbol;
  final TextStyle? style;
  final bool forceDecimals;
  final Duration duration;

  @override
  Widget build(BuildContext context) {
    final effectiveStyle = (style ?? Theme.of(context).textTheme.headlineSmall)
        ?.copyWith(fontFeatures: const [FontFeature.tabularFigures()]);
    return TweenAnimationBuilder<double>(
      tween: Tween<double>(end: value),
      duration: Motion.of(context, duration),
      curve: Motion.easeOut,
      builder: (context, animated, _) {
        return Text(
          LaundryFormatters.currency(
            animated,
            symbol,
            forceDecimals: forceDecimals,
          ),
          style: effectiveStyle,
        );
      },
    );
  }
}

/// Animates a decimal metric (such as average turnaround days).
class AnimatedDecimalCounter extends StatelessWidget {
  const AnimatedDecimalCounter({
    super.key,
    required this.value,
    this.suffix = '',
    this.style,
    this.decimals = 1,
    this.nullLabel = '—',
    this.duration = Motion.emphasized,
  });

  final double? value;
  final String suffix;
  final TextStyle? style;
  final int decimals;
  final String nullLabel;
  final Duration duration;

  @override
  Widget build(BuildContext context) {
    final effectiveStyle = (style ?? Theme.of(context).textTheme.headlineSmall)
        ?.copyWith(fontFeatures: const [FontFeature.tabularFigures()]);
    if (value == null) {
      return Text(nullLabel, style: effectiveStyle);
    }
    return TweenAnimationBuilder<double>(
      tween: Tween<double>(end: value!),
      duration: Motion.of(context, duration),
      curve: Motion.easeOut,
      builder: (context, animated, _) {
        return Text(
          '${animated.toStringAsFixed(decimals)}$suffix',
          style: effectiveStyle,
        );
      },
    );
  }
}

/// Rounded linear progress bar that smoothly animates to [value] (0..1).
class AnimatedProgressBar extends StatelessWidget {
  const AnimatedProgressBar({
    super.key,
    required this.value,
    required this.color,
    this.trackColor,
    this.height = 8,
    this.duration = Motion.emphasized,
  });

  final double value;
  final Color color;
  final Color? trackColor;
  final double height;
  final Duration duration;

  @override
  Widget build(BuildContext context) {
    final clamped = value.clamp(0.0, 1.0);
    final resolvedTrack =
        trackColor ?? Theme.of(context).colorScheme.surfaceContainerHighest;
    return Semantics(
      label: '${(clamped * 100).round()} percent',
      child: ClipRRect(
        borderRadius: BorderRadius.circular(height),
        child: SizedBox(
          height: height,
          width: double.infinity,
          child: TweenAnimationBuilder<double>(
            tween: Tween<double>(end: clamped),
            duration: Motion.of(context, duration),
            curve: Motion.easeOut,
            builder: (context, animated, _) {
              return Stack(
                fit: StackFit.expand,
                children: [
                  ColoredBox(color: resolvedTrack),
                  FractionallySizedBox(
                    alignment: Alignment.centerLeft,
                    widthFactor: animated,
                    child: DecoratedBox(
                      decoration: BoxDecoration(
                        color: color,
                        borderRadius: BorderRadius.circular(height),
                      ),
                    ),
                  ),
                ],
              );
            },
          ),
        ),
      ),
    );
  }
}
