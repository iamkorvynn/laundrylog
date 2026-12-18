import 'package:flutter_animate/flutter_animate.dart';
import 'package:material_ui/material_ui.dart';
import '../core/bag_filter.dart';
import '../core/motion.dart';
import '../core/phosphor_icons.dart';
import '../models/laundry_bag.dart';
import '../state/app_controller.dart';
import '../theme/app_theme.dart';
import '../widgets/animated_counters.dart';
import '../widgets/bag_card.dart';
import '../widgets/confirm_dialog.dart';
import '../widgets/empty_state.dart';
import '../widgets/feedback_banner.dart';
import '../widgets/skeleton_shimmer.dart';
import '../widgets/sort_sheet.dart';
import 'bag_detail_screen.dart';
import 'bag_form_screen.dart';

/// Primary dashboard showing active laundry bags, quick filters, and summary stats.
class BagsScreen extends StatefulWidget {
  const BagsScreen({
    super.key,
    required this.controller,
  });

  final AppController controller;

  @override
  State<BagsScreen> createState() => _BagsScreenState();
}

class _BagsScreenState extends State<BagsScreen> {
  final _searchController = TextEditingController();

  @override
  void initState() {
    super.initState();
    _searchController.text = widget.controller.activeSearchQuery;
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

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

  Future<void> _openBagDetail(LaundryBag bag) async {
    final id = bag.id;
    if (id == null) return;
    await Navigator.of(context).push<void>(
      LaundryPageRoute(
        builder: (_) => BagDetailScreen(
          controller: widget.controller,
          bagId: id,
        ),
      ),
    );
  }

  Future<void> _advanceStatus(LaundryBag bag) async {
    final id = bag.id;
    if (id == null) return;
    final updated = await widget.controller.advanceBagStatus(id);
    if (!mounted || updated == null) return;
    showFeedbackSnackBar(
      context,
      message: '${updated.bagCode} moved to ${updated.status.label}',
    );
  }

  Future<void> _confirmDelete(LaundryBag bag) async {
    final id = bag.id;
    if (id == null) return;
    final confirmed = await showConfirmDialog(
      context,
      title: 'Delete bag?',
      message:
          'Remove "${bag.title}" (${bag.bagCode}) and all its items? You can undo right after.',
      confirmLabel: 'Delete',
    );
    if (!confirmed || !mounted) return;
    final snapshot = await widget.controller.deleteBag(id);
    if (!mounted || snapshot == null) return;
    showFeedbackSnackBar(
      context,
      message: 'Deleted ${snapshot.bagCode}',
      actionLabel: 'Undo',
      onAction: () => widget.controller.restoreBag(snapshot),
      duration: const Duration(seconds: 5),
    );
  }

  Future<void> _pickSort() async {
    final picked = await showSortSheet(
      context,
      selected: widget.controller.activeSort,
      title: 'Sort active bags',
    );
    if (picked != null) {
      widget.controller.setActiveSort(picked);
    }
  }

  @override
  Widget build(BuildContext context) {
    final ctrl = widget.controller;
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final colors = LaundryColors.of(context);
    final stats = ctrl.stats;
    final bags = ctrl.filteredActiveBags;
    final hasAnyFilters = ctrl.activeSearchQuery.isNotEmpty ||
        ctrl.activeStatusFilter != BagStatusFilter.all;

    return Scaffold(
      appBar: AppBar(
        title: Row(
          children: [
            Container(
              width: 34,
              height: 34,
              decoration: BoxDecoration(
                color: scheme.primaryContainer,
                borderRadius: BorderRadius.circular(10),
              ),
              child: Icon(
                PhosphorIconsFill.washingMachine,
                size: 19,
                color: scheme.primary,
              ),
            ),
            const SizedBox(width: 10),
            const Text('LaundryLog'),
          ],
        ),
        actions: [
          IconButton(
            onPressed: _pickSort,
            tooltip: 'Sort bags',
            icon: const Icon(PhosphorIconsRegular.slidersHorizontal, size: 21),
          ),
          const SizedBox(width: 4),
        ],
      ),
      body: ctrl.isLoading
          ? const SkeletonShimmerList()
          : RefreshIndicator(
              onRefresh: ctrl.refresh,
              child: CustomScrollView(
                slivers: [
                  SliverToBoxAdapter(
                    child: Padding(
                      padding: const EdgeInsets.fromLTRB(16, 4, 16, 10),
                      child: Row(
                        children: [
                          Expanded(
                            child: _SummaryMetricTile(
                              label: 'Active',
                              icon: PhosphorIconsRegular.basket,
                              accent: scheme.primary,
                              child: AnimatedIntCounter(
                                value: stats.activeBags,
                                style: theme.textTheme.titleLarge?.copyWith(
                                  fontWeight: FontWeight.w800,
                                ),
                              ),
                            ),
                          ),
                          const SizedBox(width: 8),
                          Expanded(
                            child: _SummaryMetricTile(
                              label: 'Ready',
                              icon: PhosphorIconsRegular.checkCircle,
                              accent: colors.ready,
                              child: AnimatedIntCounter(
                                value: stats.readyCount,
                                style: theme.textTheme.titleLarge?.copyWith(
                                  fontWeight: FontWeight.w800,
                                  color: stats.readyCount > 0
                                      ? colors.ready
                                      : scheme.onSurface,
                                ),
                              ),
                            ),
                          ),
                          const SizedBox(width: 8),
                          Expanded(
                            child: _SummaryMetricTile(
                              label: 'Overdue',
                              icon: PhosphorIconsRegular.warning,
                              accent: stats.overdueCount > 0
                                  ? colors.overdue
                                  : scheme.onSurfaceVariant,
                              child: AnimatedIntCounter(
                                value: stats.overdueCount,
                                style: theme.textTheme.titleLarge?.copyWith(
                                  fontWeight: FontWeight.w800,
                                  color: stats.overdueCount > 0
                                      ? colors.overdue
                                      : scheme.onSurface,
                                ),
                              ),
                            ),
                          ),
                          const SizedBox(width: 8),
                          Expanded(
                            flex: 2,
                            child: _SummaryMetricTile(
                              label: 'This month',
                              icon: PhosphorIconsRegular.wallet,
                              accent: scheme.primary,
                              child: AnimatedCurrencyCounter(
                                value: stats.spendThisMonth,
                                symbol: ctrl.settings.currencySymbol,
                                style: theme.textTheme.titleLarge?.copyWith(
                                  fontWeight: FontWeight.w800,
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                  SliverToBoxAdapter(
                    child: Padding(
                      padding: const EdgeInsets.fromLTRB(16, 2, 16, 8),
                      child: TextField(
                        controller: _searchController,
                        onChanged: ctrl.setActiveSearch,
                        textInputAction: TextInputAction.search,
                        decoration: InputDecoration(
                          hintText: 'Search bag tag, item, colour, vendor…',
                          prefixIcon: const Icon(
                            PhosphorIconsRegular.magnifyingGlass,
                            size: 19,
                          ),
                          suffixIcon: ctrl.activeSearchQuery.isNotEmpty
                              ? IconButton(
                                  onPressed: () {
                                    _searchController.clear();
                                    ctrl.setActiveSearch('');
                                  },
                                  tooltip: 'Clear search',
                                  icon: const Icon(
                                    PhosphorIconsRegular.xCircle,
                                    size: 18,
                                  ),
                                )
                              : null,
                        ),
                      ),
                    ),
                  ),
                  SliverToBoxAdapter(
                    child: SizedBox(
                      height: 44,
                      child: ListView(
                        scrollDirection: Axis.horizontal,
                        padding: const EdgeInsets.symmetric(horizontal: 16),
                        children: [
                          for (final filter in [
                            BagStatusFilter.all,
                            BagStatusFilter.queued,
                            BagStatusFilter.washing,
                            BagStatusFilter.ready,
                            BagStatusFilter.overdue,
                          ])
                            Padding(
                              padding: const EdgeInsets.only(right: 8),
                              child: FilterChip(
                                label: Text(
                                  filter == BagStatusFilter.overdue &&
                                          stats.overdueCount > 0
                                      ? 'Overdue (${stats.overdueCount})'
                                      : filter.label,
                                ),
                                selected: ctrl.activeStatusFilter == filter,
                                onSelected: (_) =>
                                    ctrl.setActiveStatusFilter(filter),
                              ),
                            ),
                        ],
                      ),
                    ),
                  ),
                  if (bags.isEmpty)
                    SliverFillRemaining(
                      hasScrollBody: false,
                      child: hasAnyFilters
                          ? AnimatedEmptyState(
                              icon: PhosphorIconsRegular.magnifyingGlass,
                              title: 'No matching bags',
                              subtitle:
                                  'Try a different search term or reset your status filters.',
                              actionLabel: 'Reset filters',
                              actionIcon:
                                  PhosphorIconsRegular.arrowCounterClockwise,
                              onAction: () {
                                _searchController.clear();
                                ctrl.resetActiveFilters();
                              },
                            )
                          : AnimatedEmptyState(
                              icon: PhosphorIconsRegular.basket,
                              title: 'No active laundry bags',
                              subtitle:
                                  'Drop off your first hostel bag to track items, status stages, reminders, and spend.',
                              actionLabel: 'Add laundry bag',
                              actionIcon: PhosphorIconsBold.plus,
                              onAction: _openCreateBag,
                            ),
                    )
                  else
                    SliverPadding(
                      padding: const EdgeInsets.fromLTRB(16, 10, 16, 104),
                      sliver: SliverList.separated(
                        itemCount: bags.length,
                        separatorBuilder: (_, _) => const SizedBox(height: 12),
                        itemBuilder: (context, index) {
                          final bag = bags[index];
                          Widget card = Dismissible(
                            key: ValueKey('bag-${bag.id ?? index}'),
                            direction: DismissDirection.endToStart,
                            confirmDismiss: (_) async {
                              await _confirmDelete(bag);
                              return false;
                            },
                            background: Container(
                              alignment: Alignment.centerRight,
                              padding: const EdgeInsets.only(right: 22),
                              decoration: BoxDecoration(
                                color: scheme.errorContainer,
                                borderRadius: BorderRadius.circular(18),
                              ),
                              child: Icon(
                                PhosphorIconsFill.trash,
                                color: scheme.error,
                              ),
                            ),
                            child: BagCard(
                              bag: bag,
                              now: ctrl.now,
                              currencySymbol: ctrl.settings.currencySymbol,
                              onTap: () => _openBagDetail(bag),
                              onAdvanceStatus: () => _advanceStatus(bag),
                              onDelete: () => _confirmDelete(bag),
                            ),
                          );
                          if (!Motion.isReduced(context)) {
                            final delayMs = (index * 45).clamp(0, 270);
                            card = card
                                .animate()
                                .fadeIn(
                                  delay: Duration(milliseconds: delayMs),
                                  duration: Motion.standard,
                                  curve: Motion.easeOut,
                                )
                                .slideY(
                                  begin: 0.06,
                                  end: 0,
                                  delay: Duration(milliseconds: delayMs),
                                  duration: Motion.standard,
                                  curve: Motion.easeOut,
                                );
                          }
                          return card;
                        },
                      ),
                    ),
                ],
              ),
            ),
    );
  }
}

class _SummaryMetricTile extends StatelessWidget {
  const _SummaryMetricTile({
    required this.label,
    required this.icon,
    required this.accent,
    required this.child,
  });

  final String label;
  final IconData icon;
  final Color accent;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final colors = LaundryColors.of(context);
    final scheme = Theme.of(context).colorScheme;
    return Semantics(
      container: true,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 10),
        decoration: BoxDecoration(
          color: scheme.surface,
          borderRadius: BorderRadius.circular(15),
          border: Border.all(color: colors.cardBorder),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(icon, size: 12, color: accent),
                const SizedBox(width: 4),
                Flexible(
                  child: Text(
                    label,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontSize: 10.5,
                      fontWeight: FontWeight.w600,
                      color: scheme.onSurfaceVariant,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 5),
            FittedBox(
              fit: BoxFit.scaleDown,
              alignment: Alignment.centerLeft,
              child: child,
            ),
          ],
        ),
      ),
    );
  }
}
