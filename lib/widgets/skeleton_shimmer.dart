import 'package:material_ui/material_ui.dart';
import '../core/motion.dart';

/// Skeleton shimmer loader for laundry bag lists.
///
/// Respects reduced motion and [Motion.disableAmbientLoops] so widget tests
/// using `pumpAndSettle` never hang.
class SkeletonShimmerList extends StatefulWidget {
  const SkeletonShimmerList({
    super.key,
    this.itemCount = 4,
    this.padding = const EdgeInsets.fromLTRB(16, 12, 16, 96),
  });

  final int itemCount;
  final EdgeInsetsGeometry padding;

  @override
  State<SkeletonShimmerList> createState() => _SkeletonShimmerListState();
}

class _SkeletonShimmerListState extends State<SkeletonShimmerList>
    with SingleTickerProviderStateMixin {
  AnimationController? _controller;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final allow = Motion.allowLoops(context);
    if (allow && _controller == null) {
      _controller = AnimationController(
        vsync: this,
        duration: const Duration(milliseconds: 1200),
      )..repeat();
    } else if (!allow && _controller != null) {
      _controller!.dispose();
      _controller = null;
    }
  }

  @override
  void dispose() {
    _controller?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final base = scheme.surfaceContainerHigh;
    final highlight = scheme.surfaceContainerLowest;

    return Semantics(
      label: 'Loading laundry bags',
      excludeSemantics: true,
      child: ListView.separated(
        padding: widget.padding,
        physics: const NeverScrollableScrollPhysics(),
        itemCount: widget.itemCount,
        separatorBuilder: (_, _) => const SizedBox(height: 12),
        itemBuilder: (context, index) {
          final card = _SkeletonBagCard(base: base, highlight: highlight);
          final ctrl = _controller;
          if (ctrl == null) return card;
          return AnimatedBuilder(
            animation: ctrl,
            builder: (context, child) {
              return ShaderMask(
                blendMode: BlendMode.srcATop,
                shaderCallback: (bounds) {
                  final slide = (ctrl.value * 2.0) - 0.5;
                  return LinearGradient(
                    begin: Alignment(-1.0 + slide, -0.2),
                    end: Alignment(0.2 + slide, 0.2),
                    colors: [base, highlight.withValues(alpha: 0.7), base],
                    stops: const [0.1, 0.5, 0.9],
                  ).createShader(bounds);
                },
                child: child,
              );
            },
            child: card,
          );
        },
      ),
    );
  }
}

class _SkeletonBagCard extends StatelessWidget {
  const _SkeletonBagCard({
    required this.base,
    required this.highlight,
  });

  final Color base;
  final Color highlight;

  @override
  Widget build(BuildContext context) {
    Widget bar(double w, double h, {double r = 8}) => Container(
          width: w,
          height: h,
          decoration: BoxDecoration(
            color: base,
            borderRadius: BorderRadius.circular(r),
          ),
        );

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                bar(72, 22, r: 99),
                const Spacer(),
                bar(64, 22, r: 99),
              ],
            ),
            const SizedBox(height: 12),
            bar(180, 18),
            const SizedBox(height: 8),
            bar(120, 13),
            const SizedBox(height: 14),
            bar(double.infinity, 7, r: 99),
            const SizedBox(height: 14),
            Row(
              children: [
                bar(92, 16),
                const Spacer(),
                bar(86, 30, r: 10),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
