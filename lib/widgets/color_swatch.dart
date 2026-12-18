import 'package:material_ui/material_ui.dart';
import '../models/laundry_catalog.dart';

/// Circular color dot representing a garment color.
class ColorSwatchDot extends StatelessWidget {
  const ColorSwatchDot({
    super.key,
    required this.colorName,
    this.size = 12,
  });

  final String colorName;
  final double size;

  @override
  Widget build(BuildContext context) {
    final fill = LaundryColorPreset.colorForName(colorName);
    final outline = LaundryColorPreset.needsOutline(colorName);
    final borderColor = outline
        ? Theme.of(context).colorScheme.outline.withValues(alpha: 0.45)
        : Colors.black.withValues(alpha: 0.12);

    return Semantics(
      label: colorName.trim().isEmpty ? 'Unknown colour' : colorName.trim(),
      child: Container(
        width: size,
        height: size,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          color: fill,
          border: Border.all(color: borderColor, width: 1),
        ),
      ),
    );
  }
}

/// Overlapping strip of color swatches previewing a bag's garment colors.
class ColorSwatchRow extends StatelessWidget {
  const ColorSwatchRow({
    super.key,
    required this.colorNames,
    this.maxVisible = 4,
    this.dotSize = 13,
  });

  final List<String> colorNames;
  final int maxVisible;
  final double dotSize;

  @override
  Widget build(BuildContext context) {
    if (colorNames.isEmpty) return const SizedBox.shrink();
    final visible = colorNames.take(maxVisible).toList();
    final overflow = colorNames.length - visible.length;
    final overlap = dotSize * 0.68;
    final width = dotSize + (visible.length - 1) * overlap;

    return Semantics(
      label: 'Colours: ${colorNames.join(', ')}',
      excludeSemantics: true,
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          SizedBox(
            width: width,
            height: dotSize,
            child: Stack(
              children: [
                for (var i = 0; i < visible.length; i++)
                  Positioned(
                    left: i * overlap,
                    child: Container(
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        border: Border.all(
                          color: Theme.of(context).colorScheme.surface,
                          width: 1.5,
                        ),
                      ),
                      child: ColorSwatchDot(
                        colorName: visible[i],
                        size: dotSize - 3,
                      ),
                    ),
                  ),
              ],
            ),
          ),
          if (overflow > 0) ...[
            const SizedBox(width: 4),
            Text(
              '+$overflow',
              style: TextStyle(
                fontSize: 11,
                fontWeight: FontWeight.w600,
                color: Theme.of(context).colorScheme.onSurfaceVariant,
              ),
            ),
          ],
        ],
      ),
    );
  }
}
