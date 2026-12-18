import 'package:material_ui/material_ui.dart';
import '../core/motion.dart';
import '../core/phosphor_icons.dart';
import '../models/laundry_bag.dart';
import '../state/app_controller.dart';
import '../widgets/feedback_banner.dart';
import 'bag_form_screen.dart';
import 'bags_screen.dart';
import 'history_screen.dart';
import 'settings_screen.dart';
import 'stats_screen.dart';

/// Main Material 3 navigation shell with fade-through tab transitions.
class AppShell extends StatefulWidget {
  const AppShell({
    super.key,
    required this.controller,
  });

  final AppController controller;

  @override
  State<AppShell> createState() => _AppShellState();
}

class _AppShellState extends State<AppShell> {
  int _index = 0;

  Future<void> _openCreateBag() async {
    final created = await Navigator.of(context).push<LaundryBag>(
      LaundryPageRoute(
        fullscreenDialog: true,
        builder: (_) => BagFormScreen(controller: widget.controller),
      ),
    );
    if (!mounted || created == null) return;
    showFeedbackSnackBar(
      context,
      message: 'Added ${created.title} (${created.bagCode})',
    );
  }

  @override
  Widget build(BuildContext context) {
    final ctrl = widget.controller;
    final showFab = _index == 0 || _index == 1;
    final reduced = Motion.isReduced(context);

    final pages = [
      KeyedSubtree(
        key: const ValueKey('tab-bags'),
        child: BagsScreen(controller: ctrl),
      ),
      KeyedSubtree(
        key: const ValueKey('tab-history'),
        child: HistoryScreen(controller: ctrl),
      ),
      KeyedSubtree(
        key: const ValueKey('tab-stats'),
        child: StatsScreen(controller: ctrl),
      ),
      KeyedSubtree(
        key: const ValueKey('tab-settings'),
        child: SettingsScreen(controller: ctrl),
      ),
    ];

    return Scaffold(
      body: AnimatedSwitcher(
        duration: Motion.of(context, Motion.standard),
        switchInCurve: Motion.easeOut,
        switchOutCurve: Curves.easeInCubic,
        transitionBuilder: (child, animation) {
          if (reduced) return child;
          return FadeTransition(
            opacity: animation,
            child: SlideTransition(
              position: Tween<Offset>(
                begin: const Offset(0.02, 0),
                end: Offset.zero,
              ).animate(animation),
              child: child,
            ),
          );
        },
        child: pages[_index],
      ),
      floatingActionButton: AnimatedScale(
        scale: showFab ? 1.0 : 0.0,
        duration: Motion.of(context, Motion.fast),
        curve: Curves.easeOutBack,
        child: IgnorePointer(
          ignoring: !showFab,
          child: FloatingActionButton.extended(
            tooltip: 'Create new laundry bag',
            onPressed: _openCreateBag,
            icon: const Icon(PhosphorIconsBold.plus, size: 19),
            label: const Text('New bag'),
          ),
        ),
      ),
      bottomNavigationBar: NavigationBar(
        selectedIndex: _index,
        onDestinationSelected: (value) {
          if (value == _index) return;
          setState(() => _index = value);
        },
        destinations: const [
          NavigationDestination(
            icon: Icon(PhosphorIconsRegular.basket),
            selectedIcon: Icon(PhosphorIconsFill.basket),
            label: 'Bags',
          ),
          NavigationDestination(
            icon: Icon(PhosphorIconsRegular.clockCounterClockwise),
            selectedIcon: Icon(PhosphorIconsFill.clockCounterClockwise),
            label: 'History',
          ),
          NavigationDestination(
            icon: Icon(PhosphorIconsRegular.chartBar),
            selectedIcon: Icon(PhosphorIconsFill.chartBar),
            label: 'Stats',
          ),
          NavigationDestination(
            icon: Icon(PhosphorIconsRegular.gearSix),
            selectedIcon: Icon(PhosphorIconsFill.gearSix),
            label: 'Settings',
          ),
        ],
      ),
    );
  }
}
