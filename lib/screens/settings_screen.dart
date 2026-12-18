import 'package:material_ui/material_ui.dart';
import '../core/formatters.dart';
import '../core/motion.dart';
import '../core/phosphor_icons.dart';
import '../models/app_settings.dart';
import '../state/app_controller.dart';
import '../theme/app_theme.dart';
import '../widgets/confirm_dialog.dart';
import '../widgets/feedback_banner.dart';
import '../widgets/press_scale.dart';

/// Persisted preferences screen: theme, accent colour, defaults, reminders, data.
class SettingsScreen extends StatefulWidget {
  const SettingsScreen({
    super.key,
    required this.controller,
  });

  final AppController controller;

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  late final TextEditingController _vendorController;

  @override
  void initState() {
    super.initState();
    _vendorController =
        TextEditingController(text: widget.controller.settings.defaultVendor);
  }

  @override
  void dispose() {
    _vendorController.dispose();
    super.dispose();
  }

  Future<void> _pickDefaultReminderTime() async {
    final current = widget.controller.settings.reminderTimeOfDay;
    final picked = await showTimePicker(context: context, initialTime: current);
    if (picked == null) return;
    await widget.controller.setDefaultReminderTime(picked);
    if (!mounted) return;
    showFeedbackSnackBar(
      context,
      message:
          'Default reminder set to ${LaundryFormatters.timeOfDay(picked.hour, picked.minute)}',
    );
  }

  Future<void> _confirmClearAll() async {
    final total = widget.controller.allBags.length;
    if (total == 0) return;
    final first = await showConfirmDialog(
      context,
      title: 'Clear all laundry data?',
      message:
          'This will permanently delete all ${LaundryFormatters.bagCount(total)} and their item lists from local storage.',
      confirmLabel: 'Clear all',
      icon: PhosphorIconsRegular.trash,
    );
    if (!first || !mounted) return;
    final second = await showConfirmDialog(
      context,
      title: 'Are you sure?',
      message: 'This action cannot be undone.',
      confirmLabel: 'Delete everything',
      icon: PhosphorIconsRegular.warning,
    );
    if (!second || !mounted) return;
    await widget.controller.clearAllBags();
    if (!mounted) return;
    showFeedbackSnackBar(context, message: 'All local laundry records cleared');
  }

  @override
  Widget build(BuildContext context) {
    final ctrl = widget.controller;
    final settings = ctrl.settings;
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final colors = LaundryColors.of(context);
    final totalItems =
        ctrl.allBags.fold<int>(0, (sum, b) => sum + b.totalItemCount);

    return Scaffold(
      appBar: AppBar(title: const Text('Settings')),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 4, 16, 48),
        children: [
          const _SectionHeader(
            icon: PhosphorIconsRegular.palette,
            title: 'Appearance',
          ),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Theme mode',
                    style: theme.textTheme.labelLarge?.copyWith(
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const SizedBox(height: 10),
                  SizedBox(
                    width: double.infinity,
                    child: SegmentedButton<ThemeMode>(
                      segments: const [
                        ButtonSegment(
                          value: ThemeMode.system,
                          icon: Icon(PhosphorIconsRegular.desktop, size: 17),
                          label: Text('System'),
                        ),
                        ButtonSegment(
                          value: ThemeMode.light,
                          icon: Icon(PhosphorIconsRegular.sun, size: 17),
                          label: Text('Light'),
                        ),
                        ButtonSegment(
                          value: ThemeMode.dark,
                          icon: Icon(PhosphorIconsRegular.moon, size: 17),
                          label: Text('Dark'),
                        ),
                      ],
                      selected: {settings.themeMode},
                      onSelectionChanged: (values) =>
                          ctrl.setThemeMode(values.first),
                    ),
                  ),
                  const SizedBox(height: 18),
                  Text(
                    'Accent colour',
                    style: theme.textTheme.labelLarge?.copyWith(
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const SizedBox(height: 10),
                  Wrap(
                    spacing: 10,
                    runSpacing: 10,
                    children: [
                      for (final palette in AccentPalette.all)
                        _AccentSwatch(
                          palette: palette,
                          selected: settings.accentKey == palette.key,
                          onTap: () => ctrl.setAccentKey(palette.key),
                        ),
                    ],
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 18),
          const _SectionHeader(
            icon: PhosphorIconsRegular.sliders,
            title: 'Laundry defaults',
          ),
          Card(
            child: Column(
              children: [
                Padding(
                  padding: const EdgeInsets.fromLTRB(16, 14, 16, 14),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Currency',
                        style: theme.textTheme.labelLarge?.copyWith(
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Wrap(
                        spacing: 8,
                        runSpacing: 8,
                        children: [
                          for (final opt in CurrencyOption.all)
                            ChoiceChip(
                              label: Text('${opt.symbol} ${opt.code}'),
                              selected: settings.currencySymbol == opt.symbol,
                              onSelected: (_) =>
                                  ctrl.setCurrencySymbol(opt.symbol),
                            ),
                        ],
                      ),
                    ],
                  ),
                ),
                const Divider(),
                Padding(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
                  child: Row(
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Default turnaround',
                              style: theme.textTheme.bodyLarge?.copyWith(
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                            Text(
                              'Pre-fills expected return date for new bags',
                              style: theme.textTheme.bodySmall?.copyWith(
                                color: scheme.onSurfaceVariant,
                              ),
                            ),
                          ],
                        ),
                      ),
                      Container(
                        decoration: BoxDecoration(
                          color: scheme.surfaceContainerHigh,
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            IconButton(
                              onPressed: settings.defaultTurnaroundDays > 1
                                  ? () => ctrl.setDefaultTurnaroundDays(
                                        settings.defaultTurnaroundDays - 1,
                                      )
                                  : null,
                              icon: const Icon(PhosphorIconsBold.minus, size: 15),
                              tooltip: 'Decrease turnaround',
                            ),
                            Semantics(
                              label: 'Turnaround days: ${settings.defaultTurnaroundDays}',
                              child: AnimatedSwitcher(
                                duration: Motion.of(context, Motion.fast),
                                transitionBuilder: (child, anim) => ScaleTransition(
                                  scale: anim,
                                  child: FadeTransition(opacity: anim, child: child),
                                ),
                                child: Text(
                                  '${settings.defaultTurnaroundDays}d',
                                  key: ValueKey('turn-${settings.defaultTurnaroundDays}'),
                                  style: const TextStyle(
                                    fontWeight: FontWeight.w800,
                                    fontFeatures: [FontFeature.tabularFigures()],
                                  ),
                                ),
                              ),
                            ),
                            IconButton(
                              onPressed: settings.defaultTurnaroundDays < 30
                                  ? () => ctrl.setDefaultTurnaroundDays(
                                        settings.defaultTurnaroundDays + 1,
                                      )
                                  : null,
                              icon: const Icon(PhosphorIconsBold.plus, size: 15),
                              tooltip: 'Increase turnaround',
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
                const Divider(),
                Padding(
                  padding: const EdgeInsets.fromLTRB(16, 12, 16, 14),
                  child: TextField(
                    controller: _vendorController,
                    textCapitalization: TextCapitalization.words,
                    decoration: InputDecoration(
                      labelText: 'Default hostel laundry / vendor',
                      hintText: 'e.g., Block B Dhobi, Campus Wash',
                      prefixIcon: const Icon(
                        PhosphorIconsRegular.storefront,
                        size: 19,
                      ),
                      suffixIcon: IconButton(
                        tooltip: 'Save default vendor',
                        icon: const Icon(PhosphorIconsBold.check, size: 18),
                        onPressed: () {
                          ctrl.setDefaultVendor(_vendorController.text);
                          showFeedbackSnackBar(
                            context,
                            message: 'Default vendor saved',
                          );
                        },
                      ),
                    ),
                    onSubmitted: (val) => ctrl.setDefaultVendor(val),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 18),
          const _SectionHeader(
            icon: PhosphorIconsRegular.bellRinging,
            title: 'Pickup reminders',
          ),
          Card(
            child: Column(
              children: [
                SwitchListTile(
                  secondary: Icon(
                    settings.notificationsEnabled
                        ? PhosphorIconsFill.bellRinging
                        : PhosphorIconsRegular.bellSlash,
                    color: settings.notificationsEnabled
                        ? scheme.primary
                        : scheme.onSurfaceVariant,
                  ),
                  title: const Text(
                    'Enable pickup reminders',
                    style: TextStyle(fontWeight: FontWeight.w600),
                  ),
                  subtitle: const Text('Local alerts on expected return dates'),
                  value: settings.notificationsEnabled,
                  onChanged: ctrl.setNotificationsEnabled,
                ),
                const Divider(),
                ListTile(
                  leading: const Icon(PhosphorIconsRegular.clock, size: 21),
                  title: const Text(
                    'Default reminder time',
                    style: TextStyle(fontWeight: FontWeight.w600),
                  ),
                  trailing: Text(
                    LaundryFormatters.timeOfDay(
                      settings.reminderHour,
                      settings.reminderMinute,
                    ),
                    style: TextStyle(
                      fontWeight: FontWeight.w700,
                      color: scheme.primary,
                      fontFeatures: const [FontFeature.tabularFigures()],
                    ),
                  ),
                  onTap: _pickDefaultReminderTime,
                ),
                const Divider(),
                ListTile(
                  leading: const Icon(PhosphorIconsRegular.play, size: 20),
                  title: const Text(
                    'Send test notification',
                    style: TextStyle(fontWeight: FontWeight.w600),
                  ),
                  trailing: const Icon(PhosphorIconsRegular.caretRight, size: 17),
                  onTap: () async {
                    await ctrl.sendTestReminder();
                    if (!context.mounted) return;
                    showFeedbackSnackBar(
                      context,
                      message: 'Test reminder sent',
                    );
                  },
                ),
              ],
            ),
          ),
          const SizedBox(height: 18),
          const _SectionHeader(
            icon: PhosphorIconsRegular.database,
            title: 'Data & privacy',
          ),
          Card(
            child: Column(
              children: [
                ListTile(
                  leading: Icon(
                    PhosphorIconsRegular.shieldCheck,
                    color: colors.ready,
                    size: 21,
                  ),
                  title: const Text(
                    '100% local SQLite storage',
                    style: TextStyle(fontWeight: FontWeight.w600),
                  ),
                  subtitle: Text(
                    '${LaundryFormatters.bagCount(ctrl.allBags.length)} · ${LaundryFormatters.itemCount(totalItems)} stored on this device',
                  ),
                ),
                const Divider(),
                ListTile(
                  leading: const Icon(PhosphorIconsRegular.compass, size: 21),
                  title: const Text(
                    'Replay onboarding',
                    style: TextStyle(fontWeight: FontWeight.w600),
                  ),
                  trailing: const Icon(PhosphorIconsRegular.caretRight, size: 17),
                  onTap: ctrl.replayOnboarding,
                ),
                const Divider(),
                ListTile(
                  enabled: ctrl.allBags.isNotEmpty,
                  leading: Icon(
                    PhosphorIconsRegular.trash,
                    color: ctrl.allBags.isNotEmpty
                        ? scheme.error
                        : scheme.onSurfaceVariant,
                    size: 21,
                  ),
                  title: Text(
                    'Clear all laundry records',
                    style: TextStyle(
                      fontWeight: FontWeight.w600,
                      color: ctrl.allBags.isNotEmpty
                          ? scheme.error
                          : scheme.onSurfaceVariant,
                    ),
                  ),
                  onTap: ctrl.allBags.isNotEmpty ? _confirmClearAll : null,
                ),
              ],
            ),
          ),
          const SizedBox(height: 20),
          Center(
            child: Text(
              'LaundryLog v1.0.0 · Local SQLite · Offline-first',
              style: theme.textTheme.bodySmall?.copyWith(
                color: scheme.onSurfaceVariant,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _SectionHeader extends StatelessWidget {
  const _SectionHeader({required this.icon, required this.title});
  final IconData icon;
  final String title;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Padding(
      padding: const EdgeInsets.fromLTRB(4, 0, 4, 8),
      child: Row(
        children: [
          Icon(icon, size: 16, color: scheme.primary),
          const SizedBox(width: 7),
          Text(
            title,
            style: TextStyle(
              fontSize: 13,
              fontWeight: FontWeight.w700,
              color: scheme.onSurfaceVariant,
              letterSpacing: 0.2,
            ),
          ),
        ],
      ),
    );
  }
}

class _AccentSwatch extends StatelessWidget {
  const _AccentSwatch({
    required this.palette,
    required this.selected,
    required this.onTap,
  });

  final AccentPalette palette;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Semantics(
      button: true,
      selected: selected,
      label: '${palette.label} accent colour',
      child: PressScale(
      onTap: onTap,
      pressedScale: 0.92,
      child: AnimatedContainer(
        duration: Motion.of(context, Motion.fast),
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 7),
        decoration: BoxDecoration(
          color: selected
              ? palette.seed.withValues(alpha: 0.14)
              : scheme.surfaceContainerHigh.withValues(alpha: 0.65),
          borderRadius: BorderRadius.circular(99),
          border: Border.all(
            color: selected ? palette.seed : Colors.transparent,
            width: 1.6,
          ),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 18,
              height: 18,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: palette.seed,
              ),
              child: selected
                  ? const Icon(
                      PhosphorIconsBold.check,
                      size: 11,
                      color: Colors.white,
                    )
                  : null,
            ),
            const SizedBox(width: 7),
            Text(
              palette.label,
              style: TextStyle(
                fontSize: 12.5,
                fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
                color: scheme.onSurface,
              ),
            ),
          ],
        ),
      ),
    ),
    );
  }
}
