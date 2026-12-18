import 'package:material_ui/material_ui.dart';
import '../core/bag_filter.dart';
import '../core/motion.dart';
import '../core/phosphor_icons.dart';

/// Spring-animated bottom sheet to select a [BagSortOption].
Future<BagSortOption?> showSortSheet(
  BuildContext context, {
  required BagSortOption selected,
  List<BagSortOption> options = BagSortOption.values,
  String title = 'Sort bags by',
}) {
  return showSpringModalBottomSheet<BagSortOption>(
    context: context,
    builder: (sheetContext) {
      final theme = Theme.of(sheetContext);
      final scheme = theme.colorScheme;
      return Container(
        margin: const EdgeInsets.all(12),
        padding: const EdgeInsets.fromLTRB(16, 12, 16, 18),
        decoration: BoxDecoration(
          color: scheme.surface,
          borderRadius: BorderRadius.circular(24),
        ),
        child: SafeArea(
          top: false,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Center(
                child: Container(
                  width: 38,
                  height: 4,
                  decoration: BoxDecoration(
                    color: scheme.outlineVariant,
                    borderRadius: BorderRadius.circular(99),
                  ),
                ),
              ),
              const SizedBox(height: 16),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 6),
                child: Text(
                  title,
                  style: theme.textTheme.titleLarge?.copyWith(
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
              const SizedBox(height: 10),
              for (final option in options)
                Semantics(
                  button: true,
                  selected: option == selected,
                  label: option.label,
                  child: InkWell(
                    borderRadius: BorderRadius.circular(14),
                    onTap: () => Navigator.of(sheetContext).pop(option),
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 12,
                      ),
                      decoration: BoxDecoration(
                        color: option == selected
                            ? scheme.primaryContainer.withValues(alpha: 0.65)
                            : Colors.transparent,
                        borderRadius: BorderRadius.circular(14),
                      ),
                      child: Row(
                        children: [
                          Icon(
                            option == selected
                                ? PhosphorIconsFill.checkCircle
                                : PhosphorIconsRegular.circle,
                            size: 20,
                            color: option == selected
                                ? scheme.primary
                                : scheme.onSurfaceVariant,
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Text(
                              option.label,
                              style: TextStyle(
                                fontSize: 15,
                                fontWeight: option == selected
                                    ? FontWeight.w700
                                    : FontWeight.w500,
                                color: option == selected
                                    ? scheme.onSurface
                                    : scheme.onSurfaceVariant,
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
        ),
      );
    },
  );
}
