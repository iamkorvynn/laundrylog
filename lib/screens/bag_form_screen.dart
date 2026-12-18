import 'package:material_ui/material_ui.dart';
import '../core/formatters.dart';
import '../core/phosphor_icons.dart';
import '../core/validators.dart';
import '../models/bag_item.dart';
import '../models/laundry_bag.dart';
import '../models/laundry_catalog.dart';
import '../models/laundry_status.dart';
import '../state/app_controller.dart';
import '../theme/app_theme.dart';
import '../widgets/color_swatch.dart';
import '../widgets/feedback_banner.dart';
import '../widgets/item_editor_sheet.dart';
import '../widgets/press_scale.dart';

/// Create/edit screen for a hostel laundry bag and its garment items.
///
/// Uses `Form` inside `SingleChildScrollView` (never inside `ListView`) so
/// validation state is preserved across scroll positions.
class BagFormScreen extends StatefulWidget {
  const BagFormScreen({
    super.key,
    required this.controller,
    this.existing,
  });

  final AppController controller;
  final LaundryBag? existing;

  @override
  State<BagFormScreen> createState() => _BagFormScreenState();
}

class _BagFormScreenState extends State<BagFormScreen> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _titleController;
  late final TextEditingController _codeController;
  late final TextEditingController _vendorController;
  late final TextEditingController _costController;
  late final TextEditingController _notesController;

  late DateTime _dropOffDate;
  late DateTime _expectedReturnDate;
  late LaundryStatus _status;
  late bool _reminderEnabled;
  late TimeOfDay _reminderTime;
  late List<BagItem> _items;

  bool _saving = false;
  int _shakeTick = 0;
  String? _dateError;

  bool get _isEditing => widget.existing != null;

  @override
  void initState() {
    super.initState();
    final existing = widget.existing;
    final settings = widget.controller.settings;
    final now = widget.controller.now;
    final today = DateTime(now.year, now.month, now.day);

    _titleController = TextEditingController(text: existing?.title ?? '');
    _codeController = TextEditingController(
      text: existing?.bagCode ?? widget.controller.nextSuggestedBagCode(),
    );
    _vendorController = TextEditingController(
      text: existing?.vendorName ?? settings.defaultVendor,
    );
    _costController = TextEditingController(
      text: existing != null && existing.cost > 0
          ? existing.cost.toStringAsFixed(
              existing.cost == existing.cost.roundToDouble() ? 0 : 2,
            )
          : '',
    );
    _notesController = TextEditingController(text: existing?.notes ?? '');

    _dropOffDate = existing?.dropOffDate ?? today;
    _expectedReturnDate = existing?.expectedReturnDate ??
        today.add(Duration(days: settings.defaultTurnaroundDays));
    _status = existing?.status ?? LaundryStatus.queued;
    _reminderEnabled =
        existing?.reminderEnabled ?? settings.notificationsEnabled;
    final rt = existing?.reminderTime;
    _reminderTime = rt != null
        ? TimeOfDay(hour: rt.hour, minute: rt.minute)
        : settings.reminderTimeOfDay;
    _items = List<BagItem>.from(existing?.items ?? const []);
  }

  @override
  void dispose() {
    _titleController.dispose();
    _codeController.dispose();
    _vendorController.dispose();
    _costController.dispose();
    _notesController.dispose();
    super.dispose();
  }

  Future<void> _pickDropOffDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _dropOffDate,
      firstDate: DateTime(2020),
      lastDate: DateTime(2035),
    );
    if (picked == null) return;
    setState(() {
      _dropOffDate = picked;
      if (_expectedReturnDate.isBefore(picked)) {
        _expectedReturnDate = picked.add(
          Duration(days: widget.controller.settings.defaultTurnaroundDays),
        );
      }
      _dateError =
          LaundryValidators.validateDateOrder(_dropOffDate, _expectedReturnDate);
    });
  }

  Future<void> _pickExpectedDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate:
          _expectedReturnDate.isBefore(_dropOffDate) ? _dropOffDate : _expectedReturnDate,
      firstDate: _dropOffDate,
      lastDate: DateTime(2035),
    );
    if (picked == null) return;
    setState(() {
      _expectedReturnDate = picked;
      _dateError =
          LaundryValidators.validateDateOrder(_dropOffDate, _expectedReturnDate);
    });
  }

  void _applyTurnaroundPreset(int days) {
    setState(() {
      _expectedReturnDate = DateTime(
        _dropOffDate.year,
        _dropOffDate.month,
        _dropOffDate.day,
      ).add(Duration(days: days));
      _dateError = null;
    });
  }

  Future<void> _pickReminderTime() async {
    final picked =
        await showTimePicker(context: context, initialTime: _reminderTime);
    if (picked == null) return;
    setState(() => _reminderTime = picked);
  }

  Future<void> _addItem() async {
    final added = await showItemEditorSheet(context);
    if (added == null) return;
    setState(() => _items.add(added));
  }

  Future<void> _editItem(int index) async {
    final updated = await showItemEditorSheet(
      context,
      existing: _items[index],
    );
    if (updated == null) return;
    setState(() => _items[index] = updated);
  }

  void _removeItem(int index) {
    setState(() => _items.removeAt(index));
  }

  Future<void> _submit() async {
    if (_saving) return;
    final formValid = _formKey.currentState?.validate() ?? false;
    final dateErr =
        LaundryValidators.validateDateOrder(_dropOffDate, _expectedReturnDate);
    if (!formValid || dateErr != null) {
      setState(() {
        _dateError = dateErr;
        _shakeTick++;
      });
      return;
    }

    setState(() => _saving = true);
    try {
      final now = widget.controller.now;
      final reminderDt = _reminderEnabled
          ? DateTime(
              _expectedReturnDate.year,
              _expectedReturnDate.month,
              _expectedReturnDate.day,
              _reminderTime.hour,
              _reminderTime.minute,
            )
          : null;

      final collectedDate = _status == LaundryStatus.collected
          ? (widget.existing?.collectedDate ?? now)
          : null;

      final bag = LaundryBag(
        id: widget.existing?.id,
        bagCode: _codeController.text.trim(),
        title: _titleController.text.trim(),
        vendorName: _vendorController.text.trim().isEmpty
            ? null
            : _vendorController.text.trim(),
        dropOffDate: _dropOffDate,
        expectedReturnDate: _expectedReturnDate,
        collectedDate: collectedDate,
        status: _status,
        cost: LaundryValidators.parseCost(_costController.text),
        notes: _notesController.text.trim().isEmpty
            ? null
            : _notesController.text.trim(),
        reminderEnabled: _reminderEnabled,
        reminderTime: reminderDt,
        createdAt: widget.existing?.createdAt ?? now,
        updatedAt: now,
        items: _items,
        history: widget.existing?.history ?? const [],
      );

      final saved = _isEditing
          ? await widget.controller.updateBag(bag)
          : await widget.controller.addBag(bag);
      if (!mounted) return;
      Navigator.of(context).pop(saved);
    } catch (e) {
      if (!mounted) return;
      setState(() => _saving = false);
      showFeedbackSnackBar(
        context,
        message: 'Could not save bag: $e',
        isError: true,
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final colors = LaundryColors.of(context);
    final symbol = widget.controller.settings.currencySymbol;
    final totalGarments = _items.fold<int>(0, (sum, i) => sum + i.count);

    return Scaffold(
      appBar: AppBar(
        title: Text(_isEditing ? 'Edit laundry bag' : 'New laundry bag'),
        leading: IconButton(
          icon: const Icon(PhosphorIconsRegular.x, size: 22),
          tooltip: 'Close',
          onPressed: () => Navigator.of(context).pop(),
        ),
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 32),
          child: Form(
            key: _formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Card(
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const _FormSectionTitle(
                          icon: PhosphorIconsRegular.tag,
                          title: 'Bag details',
                        ),
                        const SizedBox(height: 12),
                        TextFormField(
                          controller: _titleController,
                          textCapitalization: TextCapitalization.sentences,
                          decoration: const InputDecoration(
                            labelText: 'Bag label *',
                            hintText: 'e.g., Weekly cottons, Bedsheets',
                            prefixIcon:
                                Icon(PhosphorIconsRegular.basket, size: 19),
                          ),
                          validator: LaundryValidators.validateTitle,
                        ),
                        const SizedBox(height: 12),
                        Row(
                          children: [
                            Expanded(
                              flex: 3,
                              child: TextFormField(
                                controller: _codeController,
                                textCapitalization:
                                    TextCapitalization.characters,
                                decoration: const InputDecoration(
                                  labelText: 'Tag / code *',
                                  hintText: 'BAG-001',
                                  prefixIcon:
                                      Icon(PhosphorIconsRegular.hash, size: 18),
                                ),
                                validator: LaundryValidators.validateBagCode,
                              ),
                            ),
                            const SizedBox(width: 10),
                            Expanded(
                              flex: 2,
                              child: TextFormField(
                                controller: _costController,
                                keyboardType:
                                    const TextInputType.numberWithOptions(
                                  decimal: true,
                                ),
                                decoration: InputDecoration(
                                  labelText: 'Cost ($symbol)',
                                  hintText: '0',
                                  prefixIcon: const Icon(
                                    PhosphorIconsRegular.wallet,
                                    size: 18,
                                  ),
                                ),
                                validator: LaundryValidators.validateCost,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 12),
                        TextFormField(
                          controller: _vendorController,
                          textCapitalization: TextCapitalization.words,
                          decoration: const InputDecoration(
                            labelText: 'Laundry service / vendor (optional)',
                            hintText: 'e.g., Block B Dhobi',
                            prefixIcon: Icon(
                              PhosphorIconsRegular.storefront,
                              size: 19,
                            ),
                          ),
                          validator: LaundryValidators.validateVendor,
                        ),
                      ],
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
                        const _FormSectionTitle(
                          icon: PhosphorIconsRegular.calendar,
                          title: 'Schedule & status',
                        ),
                        const SizedBox(height: 12),
                        Row(
                          children: [
                            Expanded(
                              child: _DateFieldTile(
                                label: 'Drop-off',
                                dateText:
                                    LaundryFormatters.fullDate(_dropOffDate),
                                icon: PhosphorIconsRegular.calendarBlank,
                                onTap: _pickDropOffDate,
                              ),
                            ),
                            const SizedBox(width: 10),
                            Expanded(
                              child: _DateFieldTile(
                                label: 'Expected return',
                                dateText: LaundryFormatters.fullDate(
                                  _expectedReturnDate,
                                ),
                                icon: PhosphorIconsRegular.calendarCheck,
                                onTap: _pickExpectedDate,
                                hasError: _dateError != null,
                              ),
                            ),
                          ],
                        ),
                        if (_dateError != null) ...[
                          const SizedBox(height: 6),
                          Text(
                            _dateError!,
                            style: TextStyle(
                              fontSize: 12,
                              color: scheme.error,
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                        ],
                        const SizedBox(height: 10),
                        Wrap(
                          spacing: 7,
                          runSpacing: 7,
                          children: [
                            for (final d in [1, 2, 3, 5, 7])
                              ActionChip(
                                label: Text('+$d day${d == 1 ? '' : 's'}'),
                                onPressed: () => _applyTurnaroundPreset(d),
                              ),
                          ],
                        ),
                        const SizedBox(height: 14),
                        Text(
                          'Pipeline stage',
                          style: theme.textTheme.labelMedium?.copyWith(
                            color: scheme.onSurfaceVariant,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        const SizedBox(height: 8),
                        Wrap(
                          spacing: 8,
                          runSpacing: 8,
                          children: [
                            for (final status in LaundryStatus.values)
                              ChoiceChip(
                                avatar: Icon(
                                  status.icon,
                                  size: 15,
                                  color: _status == status
                                      ? colors.forStatus(status)
                                      : scheme.onSurfaceVariant,
                                ),
                                label: Text(status.label),
                                selected: _status == status,
                                onSelected: (_) =>
                                    setState(() => _status = status),
                              ),
                          ],
                        ),
                      ],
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
                            const _FormSectionTitle(
                              icon: PhosphorIconsRegular.tShirt,
                              title: 'Items in bag',
                            ),
                            const Spacer(),
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 9,
                                vertical: 3,
                              ),
                              decoration: BoxDecoration(
                                color: scheme.primaryContainer,
                                borderRadius: BorderRadius.circular(99),
                              ),
                              child: Text(
                                LaundryFormatters.itemCount(totalGarments),
                                style: TextStyle(
                                  fontSize: 11.5,
                                  fontWeight: FontWeight.w700,
                                  color: scheme.onPrimaryContainer,
                                ),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 10),
                        if (_items.isEmpty)
                          Container(
                            width: double.infinity,
                            padding: const EdgeInsets.symmetric(
                              horizontal: 14,
                              vertical: 16,
                            ),
                            decoration: BoxDecoration(
                              color: colors.subtleSurface,
                              borderRadius: BorderRadius.circular(12),
                            ),
                            child: Text(
                              'No garments listed yet. Add shirts, jeans, towels, or bedsheets to keep count.',
                              style: theme.textTheme.bodySmall?.copyWith(
                                color: scheme.onSurfaceVariant,
                              ),
                            ),
                          )
                        else
                          Column(
                            children: [
                              for (var i = 0; i < _items.length; i++)
                                Padding(
                                  padding: const EdgeInsets.only(bottom: 8),
                                  child: _DraftItemTile(
                                    item: _items[i],
                                    onEdit: () => _editItem(i),
                                    onDelete: () => _removeItem(i),
                                  ),
                                ),
                            ],
                          ),
                        const SizedBox(height: 10),
                        SizedBox(
                          width: double.infinity,
                          child: OutlinedButton.icon(
                            onPressed: _addItem,
                            icon: const Icon(PhosphorIconsBold.plus, size: 16),
                            label: const Text('Add item'),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 14),
                Card(
                  child: Column(
                    children: [
                      SwitchListTile(
                        secondary: Icon(
                          _reminderEnabled
                              ? PhosphorIconsFill.bellRinging
                              : PhosphorIconsRegular.bellSlash,
                          color: _reminderEnabled
                              ? scheme.primary
                              : scheme.onSurfaceVariant,
                        ),
                        title: const Text(
                          'Pickup reminder',
                          style: TextStyle(fontWeight: FontWeight.w600),
                        ),
                        subtitle: const Text(
                          'Notify me on the expected return date',
                        ),
                        value: _reminderEnabled,
                        onChanged: (v) => setState(() => _reminderEnabled = v),
                      ),
                      if (_reminderEnabled) ...[
                        const Divider(),
                        ListTile(
                          leading:
                              const Icon(PhosphorIconsRegular.clock, size: 20),
                          title: const Text(
                            'Reminder time',
                            style: TextStyle(fontWeight: FontWeight.w600),
                          ),
                          trailing: Text(
                            LaundryFormatters.timeOfDay(
                              _reminderTime.hour,
                              _reminderTime.minute,
                            ),
                            style: TextStyle(
                              fontWeight: FontWeight.w700,
                              color: scheme.primary,
                            ),
                          ),
                          onTap: _pickReminderTime,
                        ),
                      ],
                    ],
                  ),
                ),
                const SizedBox(height: 14),
                Card(
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: TextFormField(
                      controller: _notesController,
                      maxLines: 3,
                      maxLength: LaundryValidators.maxNotesLength,
                      decoration: const InputDecoration(
                        labelText: 'Notes (optional)',
                        hintText: 'Care instructions, missing button, etc.',
                        alignLabelWithHint: true,
                      ),
                      validator: LaundryValidators.validateNotes,
                    ),
                  ),
                ),
                const SizedBox(height: 20),
                ShakeOnTrigger(
                  triggerCount: _shakeTick,
                  child: SizedBox(
                    width: double.infinity,
                    child: FilledButton.icon(
                      onPressed: _saving ? null : _submit,
                      icon: const Icon(PhosphorIconsBold.check, size: 18),
                      label: Text(_isEditing ? 'Save changes' : 'Save bag'),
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

class _FormSectionTitle extends StatelessWidget {
  const _FormSectionTitle({required this.icon, required this.title});
  final IconData icon;
  final String title;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(icon, size: 17, color: scheme.primary),
        const SizedBox(width: 7),
        Text(
          title,
          style: Theme.of(context).textTheme.titleSmall?.copyWith(
                fontWeight: FontWeight.w700,
              ),
        ),
      ],
    );
  }
}

class _DateFieldTile extends StatelessWidget {
  const _DateFieldTile({
    required this.label,
    required this.dateText,
    required this.icon,
    required this.onTap,
    this.hasError = false,
  });

  final String label;
  final String dateText;
  final IconData icon;
  final VoidCallback onTap;
  final bool hasError;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final colors = LaundryColors.of(context);
    return PressScale(
      onTap: onTap,
      pressedScale: 0.96,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 11),
        decoration: BoxDecoration(
          color: scheme.surfaceContainer,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(
            color: hasError ? scheme.error : colors.cardBorder,
            width: hasError ? 1.4 : 1.0,
          ),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              label,
              style: TextStyle(
                fontSize: 11,
                fontWeight: FontWeight.w600,
                color: scheme.onSurfaceVariant,
              ),
            ),
            const SizedBox(height: 5),
            Row(
              children: [
                Icon(icon, size: 15, color: scheme.primary),
                const SizedBox(width: 6),
                Expanded(
                  child: Text(
                    dateText,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w700,
                      fontFeatures: [FontFeature.tabularFigures()],
                    ),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _DraftItemTile extends StatelessWidget {
  const _DraftItemTile({
    required this.item,
    required this.onEdit,
    required this.onDelete,
  });

  final BagItem item;
  final VoidCallback onEdit;
  final VoidCallback onDelete;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final colors = LaundryColors.of(context);
    return InkWell(
      borderRadius: BorderRadius.circular(12),
      onTap: onEdit,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 9),
        decoration: BoxDecoration(
          color: colors.subtleSurface,
          borderRadius: BorderRadius.circular(12),
        ),
        child: Row(
          children: [
            Icon(
              GarmentTypeCatalog.iconFor(item.itemType),
              size: 18,
              color: scheme.primary,
            ),
            const SizedBox(width: 10),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    '${item.count}× ${item.itemType}',
                    style: const TextStyle(
                      fontSize: 13.5,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  Row(
                    children: [
                      ColorSwatchDot(colorName: item.color, size: 10),
                      const SizedBox(width: 5),
                      Text(
                        item.color,
                        style: TextStyle(
                          fontSize: 12,
                          color: scheme.onSurfaceVariant,
                        ),
                      ),
                      if (item.notes != null && item.notes!.isNotEmpty) ...[
                        Text(
                          ' · ${item.notes}',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            fontSize: 12,
                            color: scheme.onSurfaceVariant,
                          ),
                        ),
                      ],
                    ],
                  ),
                ],
              ),
            ),
            IconButton(
              onPressed: onDelete,
              icon: Icon(
                PhosphorIconsRegular.trash,
                size: 17,
                color: scheme.error,
              ),
              tooltip: 'Remove item',
            ),
          ],
        ),
      ),
    );
  }
}
