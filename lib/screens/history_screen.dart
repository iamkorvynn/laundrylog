import 'package:flutter_animate/flutter_animate.dart';
import 'package:material_ui/material_ui.dart';
import '../core/bag_filter.dart';
import '../core/formatters.dart';
import '../core/motion.dart';
import '../core/phosphor_icons.dart';
import '../models/laundry_bag.dart';
import '../state/app_controller.dart';
import '../theme/app_theme.dart';
import '../widgets/bag_card.dart';
import '../widgets/empty_state.dart';
import '../widgets/feedback_banner.dart';
import '../widgets/skeleton_shimmer.dart';
import '../widgets/sort_sheet.dart';
import 'bag_detail_screen.dart';

/// Archive of collected laundry bags grouped by month with spend totals.
class HistoryScreen extends StatefulWidget {
  const HistoryScreen({
    super.key,
    required this.controller,
  });

  final AppController controller;

  @override
  State<HistoryScreen> createState() => _HistoryScreenState();
}

class _HistoryScreenState extends State<HistoryScreen> {
  final _searchController = TextEditingController();

  @override
  void initState() {
    super.initState();
    _searchController.text = widget.controller.historySearchQuery;
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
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

  Future<void> _duplicate(LaundryBag bag) async {
    final copy = await widget.controller.duplicateBag(bag);
    if (!mounted) return;
    showFeedbackSnackBar(
      context,
      message: 'Created repeat bag ${copy.bagCode}',
    );
  }

  Future<void> _pickSort() async {
    final picked = await showSortSheet(
      context,
      selected: widget.controller.historySort,
      title: 'Sort history',
      options: const [
        BagSortOption.newestDropOff,
        BagSortOption.oldestDropOff,
        BagSortOption.highestCost,
        BagSortOption.lowestCost,
        BagSortOption.mostItems,
      ],
    );
    if (picked != null) {
      widget.controller.setHistorySort(picked);
    }
  }

  @override
  Widget build(BuildContext context) {
    final ctrl = widget.controller;
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final bags = ctrl.filteredHistoryBags;
    final grouped = BagQueryEngine.groupByMonth(bags);
    final hasFilters = ctrl.historySearchQuery.isNotEmpty ||
        ctrl.historyDateFilter != BagDateFilter.allTime;

    return Scaffold(
      appBar: AppBar(
        title: const Text('History'),
        actions: [
          IconButton(
            onPressed: _pickSort,
            tooltip: 'Sort history',
            icon: const Icon(PhosphorIconsRegular.slidersHorizontal, size: 21),
          ),
          const SizedBox(width: 4),
        ],
      ),
      body: ctrl.isLoading
          ? const SkeletonShimmerList()
          : CustomScrollView(
              slivers: [
                SliverToBoxAdapter(
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(16, 4, 16, 8),
                    child: TextField(
                      controller: _searchController,
                      onChanged: ctrl.setHistorySearch,
                      textInputAction: TextInputAction.search,
                      decoration: InputDecoration(
                        hintText: 'Search past bags, vendors, items…',
                        prefixIcon: const Icon(
                          PhosphorIconsRegular.magnifyingGlass,
                          size: 19,
                        ),
                        suffixIcon: ctrl.historySearchQuery.isNotEmpty
                            ? IconButton(
                                onPressed: () {
                                  _searchController.clear();
                                  ctrl.setHistorySearch('');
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
                        for (final range in BagDateFilter.values)
                          Padding(
                            padding: const EdgeInsets.only(right: 8),
                            child: FilterChip(
                              label: Text(range.label),
                              selected: ctrl.historyDateFilter == range,
                              onSelected: (_) =>
                                  ctrl.setHistoryDateFilter(range),
                            ),
                          ),
                      ],
                    ),
                  ),
                ),
                if (bags.isEmpty)
                  SliverFillRemaining(
                    hasScrollBody: false,
                    child: hasFilters
                        ? AnimatedEmptyState(
                            icon: PhosphorIconsRegular.funnelSimple,
                            title: 'No bags in this range',
                            subtitle:
                                'Adjust your search query or pick a wider date window.',
                            actionLabel: 'Reset filters',
                            actionIcon:
                                PhosphorIconsRegular.arrowCounterClockwise,
                            onAction: () {
                              _searchController.clear();
                              ctrl.resetHistoryFilters();
                            },
                          )
                        : const AnimatedEmptyState(
                            icon: PhosphorIconsRegular.clockCounterClockwise,
                            title: 'No past bags yet',
                            subtitle:
                                'Once you mark a laundry bag as Collected, it appears here grouped by month with spend totals.',
                          ),
                  )
                else
                  SliverPadding(
                    padding: const EdgeInsets.fromLTRB(16, 10, 16, 104),
                    sliver: SliverList.list(
                      children: [
                        for (final entry in grouped.entries) ...[
                          _MonthGroupHeader(
                            month: entry.key,
                            bags: entry.value,
                            currencySymbol: ctrl.settings.currencySymbol,
                          ),
                          const SizedBox(height: 8),
                          for (var i = 0; i < entry.value.length; i++) ...[
                            _buildAnimatedCard(
                              context,
                              entry.value[i],
                              i,
                              ctrl,
                              scheme,
                            ),
                            const SizedBox(height: 12),
                          ],
                          const SizedBox(height: 6),
                        ],
                      ],
                    ),
                  ),
              ],
            ),
    );
  }

  Widget _buildAnimatedCard(
    BuildContext context,
    LaundryBag bag,
    int index,
    AppController ctrl,
    ColorScheme scheme,
  ) {
    Widget card = BagCard(
      bag: bag,
      now: ctrl.now,
      currencySymbol: ctrl.settings.currencySymbol,
      onTap: () => _openBagDetail(bag),
      onDuplicate: () => _duplicate(bag),
    );
    if (!Motion.isReduced(context)) {
      final delayMs = (index * 40).clamp(0, 220);
      card = card
          .animate()
          .fadeIn(delay: Duration(milliseconds: delayMs), duration: Motion.standard)
          .slideY(
            begin: 0.05,
            end: 0,
            delay: Duration(milliseconds: delayMs),
            duration: Motion.standard,
          );
    }
    return card;
  }
}

class _MonthGroupHeader extends StatelessWidget {
  const _MonthGroupHeader({
    required this.month,
    required this.bags,
    required this.currencySymbol,
  });

  final DateTime month;
  final List<LaundryBag> bags;
  final String currencySymbol;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final colors = LaundryColors.of(context);
    final total = bags.fold<double>(0.0, (sum, b) => sum + b.cost);

    return Semantics(
      header: true,
      label:
          '${LaundryFormatters.monthYear(month)}, ${LaundryFormatters.bagCount(bags.length)}, total ${LaundryFormatters.currency(total, currencySymbol)}',
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
        decoration: BoxDecoration(
          color: colors.subtleSurface,
          borderRadius: BorderRadius.circular(12),
        ),
        child: Row(
          children: [
            Icon(
              PhosphorIconsRegular.calendar,
              size: 15,
              color: scheme.primary,
            ),
            const SizedBox(width: 8),
            Expanded(
              child: Text(
                LaundryFormatters.monthYear(month),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: theme.textTheme.titleSmall?.copyWith(
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
            const SizedBox(width: 8),
            Text(
              '${LaundryFormatters.bagCount(bags.length)} · ${LaundryFormatters.currency(total, currencySymbol)}',
              style: theme.textTheme.labelMedium?.copyWith(
                color: scheme.onSurfaceVariant,
                fontWeight: FontWeight.w700,
                fontFeatures: const [FontFeature.tabularFigures()],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
