import 'package:material_ui/material_ui.dart';
import '../core/motion.dart';
import '../core/phosphor_icons.dart';
import '../core/validators.dart';
import '../models/bag_item.dart';
import '../models/laundry_catalog.dart';
import 'color_swatch.dart';
import 'feedback_banner.dart';
import 'press_scale.dart';

/// Opens a spring-physics bottom sheet to add or edit a [BagItem].
Future<BagItem?> showItemEditorSheet(
  BuildContext context, {
  BagItem? existing,
}) {
  return showSpringModalBottomSheet<BagItem>(
    context: context,
    isScrollControlled: true,
    builder: (sheetContext) => _ItemEditorSheet(existing: existing),
  );
}

class _ItemEditorSheet extends StatefulWidget {
  const _ItemEditorSheet({this.existing});

  final BagItem? existing;

  @override
  State<_ItemEditorSheet> createState() => _ItemEditorSheetState();
}

class _ItemEditorSheetState extends State<_ItemEditorSheet> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _typeController;
  late final TextEditingController _colorController;
  late final TextEditingController _notesController;
  late int _count;
  int _shakeTick = 0;

  @override
  void initState() {
    super.initState();
    _typeController =
        TextEditingController(text: widget.existing?.itemType ?? 'Shirt');
    _colorController =
        TextEditingController(text: widget.existing?.color ?? 'White');
    _notesController =
        TextEditingController(text: widget.existing?.notes ?? '');
    _count = widget.existing?.count ?? 1;
  }

  @override
  void dispose() {
    _typeController.dispose();
    _colorController.dispose();
    _notesController.dispose();
    super.dispose();
  }

  void _save() {
    final valid = _formKey.currentState?.validate() ?? false;
    final countError = LaundryValidators.validateItemCount(_count);
    if (!valid || countError != null) {
      setState(() => _shakeTick++);
      return;
    }
    Navigator.of(context).pop(
      BagItem(
        id: widget.existing?.id,
        bagId: widget.existing?.bagId,
        itemType: _typeController.text.trim(),
        count: _count,
        color: _colorController.text.trim(),
        notes: _notesController.text.trim().isEmpty
            ? null
            : _notesController.text.trim(),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final isEdit = widget.existing != null;

    return Container(
      margin: const EdgeInsets.fromLTRB(12, 48, 12, 12),
      decoration: BoxDecoration(
        color: scheme.surface,
        borderRadius: BorderRadius.circular(24),
      ),
      child: SafeArea(
        top: false,
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(20, 12, 20, 20),
          child: Form(
            key: _formKey,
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
                Row(
                  children: [
                    Text(
                      isEdit ? 'Edit item' : 'Add laundry item',
                      style: theme.textTheme.titleLarge?.copyWith(
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const Spacer(),
                    IconButton(
                      onPressed: () => Navigator.of(context).pop(),
                      icon: const Icon(PhosphorIconsRegular.x, size: 20),
                      tooltip: 'Close',
                    ),
                  ],
                ),
                const SizedBox(height: 10),
                Text(
                  'Garment type',
                  style: theme.textTheme.labelLarge?.copyWith(
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 8),
                Wrap(
                  spacing: 7,
                  runSpacing: 7,
                  children: [
                    for (final type in GarmentTypeCatalog.suggestions.take(12))
                      ChoiceChip(
                        avatar: Icon(
                          GarmentTypeCatalog.iconFor(type),
                          size: 15,
                          color: _typeController.text.trim() == type
                              ? scheme.onPrimaryContainer
                              : scheme.onSurfaceVariant,
                        ),
                        label: Text(type),
                        selected: _typeController.text.trim() == type,
                        onSelected: (_) => setState(() {
                          _typeController.text = type;
                        }),
                      ),
                  ],
                ),
                const SizedBox(height: 12),
                TextFormField(
                  controller: _typeController,
                  textCapitalization: TextCapitalization.words,
                  decoration: const InputDecoration(
                    labelText: 'Item type',
                    hintText: 'e.g., Shirt, Kurta, Bedsheet',
                    prefixIcon: Icon(PhosphorIconsRegular.tShirt, size: 19),
                  ),
                  validator: LaundryValidators.validateItemType,
                  onChanged: (_) => setState(() {}),
                ),
                const SizedBox(height: 16),
                Row(
                  children: [
                    Text(
                      'Quantity',
                      style: theme.textTheme.labelLarge?.copyWith(
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const Spacer(),
                    Container(
                      decoration: BoxDecoration(
                        color: scheme.surfaceContainerHigh,
                        borderRadius: BorderRadius.circular(14),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          IconButton(
                            onPressed: _count > LaundryValidators.minItemCount
                                ? () => setState(() => _count--)
                                : null,
                            icon: const Icon(PhosphorIconsBold.minus, size: 16),
                            tooltip: 'Decrease count',
                          ),
                          SizedBox(
                            width: 38,
                            child: Semantics(
                              label: 'Quantity: $_count',
                              child: Text(
                                '$_count',
                                textAlign: TextAlign.center,
                                style: theme.textTheme.titleMedium?.copyWith(
                                  fontWeight: FontWeight.w800,
                                  fontFeatures: const [
                                    FontFeature.tabularFigures(),
                                  ],
                                ),
                              ),
                            ),
                          ),
                          IconButton(
                            onPressed: _count < LaundryValidators.maxItemCount
                                ? () => setState(() => _count++)
                                : null,
                            icon: const Icon(PhosphorIconsBold.plus, size: 16),
                            tooltip: 'Increase count',
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 16),
                Text(
                  'Colour',
                  style: theme.textTheme.labelLarge?.copyWith(
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 8),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: [
                    for (final preset in LaundryColorPreset.presets)
                      _ColorChoiceChip(
                        preset: preset,
                        selected: _colorController.text.trim().toLowerCase() ==
                            preset.name.toLowerCase(),
                        onTap: () => setState(() {
                          _colorController.text = preset.name;
                        }),
                      ),
                  ],
                ),
                const SizedBox(height: 12),
                TextFormField(
                  controller: _colorController,
                  textCapitalization: TextCapitalization.words,
                  decoration: InputDecoration(
                    labelText: 'Colour name',
                    hintText: 'e.g., Navy, White, Multi',
                    prefixIcon: Padding(
                      padding: const EdgeInsets.all(14),
                      child: ColorSwatchDot(
                        colorName: _colorController.text,
                        size: 16,
                      ),
                    ),
                  ),
                  validator: LaundryValidators.validateItemColor,
                  onChanged: (_) => setState(() {}),
                ),
                const SizedBox(height: 12),
                TextFormField(
                  controller: _notesController,
                  maxLength: 80,
                  decoration: const InputDecoration(
                    labelText: 'Item note (optional)',
                    hintText: 'e.g., Cold wash, stain on collar',
                    prefixIcon: Icon(PhosphorIconsRegular.note, size: 19),
                  ),
                ),
                const SizedBox(height: 14),
                ShakeOnTrigger(
                  triggerCount: _shakeTick,
                  child: SizedBox(
                    width: double.infinity,
                    child: FilledButton.icon(
                      onPressed: _save,
                      icon: const Icon(PhosphorIconsBold.check, size: 18),
                      label: Text(isEdit ? 'Save item' : 'Add to bag'),
                    ),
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

class _ColorChoiceChip extends StatelessWidget {
  const _ColorChoiceChip({
    required this.preset,
    required this.selected,
    required this.onTap,
  });

  final LaundryColorPreset preset;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return PressScale(
      onTap: onTap,
      pressedScale: 0.92,
      child: AnimatedContainer(
        duration: Motion.of(context, Motion.fast),
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
        decoration: BoxDecoration(
          color: selected
              ? scheme.primaryContainer
              : scheme.surfaceContainerHigh.withValues(alpha: 0.6),
          borderRadius: BorderRadius.circular(99),
          border: Border.all(
            color: selected ? scheme.primary : Colors.transparent,
            width: 1.4,
          ),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            ColorSwatchDot(colorName: preset.name, size: 13),
            const SizedBox(width: 6),
            Text(
              preset.name,
              style: TextStyle(
                fontSize: 12,
                fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
                color: selected ? scheme.onPrimaryContainer : scheme.onSurface,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
