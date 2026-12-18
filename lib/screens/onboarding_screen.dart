import 'package:flutter_animate/flutter_animate.dart';
import 'package:material_ui/material_ui.dart';
import '../core/motion.dart';
import '../core/phosphor_icons.dart';
import '../theme/app_theme.dart';
import '../widgets/press_scale.dart';

/// 3-page skippable animated onboarding flow shown on first launch.
class OnboardingScreen extends StatefulWidget {
  const OnboardingScreen({
    super.key,
    required this.onFinish,
  });

  final VoidCallback onFinish;

  @override
  State<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends State<OnboardingScreen> {
  final _controller = PageController();
  int _pageIndex = 0;

  static const _pages = [
    _OnboardingPageData(
      icon: PhosphorIconsFill.basket,
      accentIcon: PhosphorIconsRegular.tShirt,
      secondaryIcon: PhosphorIconsRegular.tag,
      title: 'Track every laundry bag',
      subtitle:
          'Log each hostel drop-off with garment types, counts, colours, and bag tag numbers in seconds.',
      stepLabel: '1 of 3',
    ),
    _OnboardingPageData(
      icon: PhosphorIconsFill.washingMachine,
      accentIcon: PhosphorIconsRegular.bellRinging,
      secondaryIcon: PhosphorIconsRegular.checkCircle,
      title: 'Never miss a pickup',
      subtitle:
          'Move bags from Queued to Washing, Ready, and Collected with overdue highlights and local reminders.',
      stepLabel: '2 of 3',
    ),
    _OnboardingPageData(
      icon: PhosphorIconsFill.chartBar,
      accentIcon: PhosphorIconsRegular.wallet,
      secondaryIcon: PhosphorIconsRegular.clock,
      title: 'Know your spend & speed',
      subtitle:
          'Review monthly laundry spend, turnaround days, and searchable bag history — 100% offline in SQLite.',
      stepLabel: '3 of 3',
    ),
  ];

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _next() {
    if (_pageIndex < _pages.length - 1) {
      _controller.nextPage(
        duration: Motion.of(context, Motion.standard),
        curve: Motion.easeOut,
      );
    } else {
      widget.onFinish();
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final isLast = _pageIndex == _pages.length - 1;

    return Scaffold(
      body: SafeArea(
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 12, 16, 4),
              child: Row(
                children: [
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 10,
                      vertical: 5,
                    ),
                    decoration: BoxDecoration(
                      color: scheme.primaryContainer,
                      borderRadius: BorderRadius.circular(99),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(
                          PhosphorIconsFill.washingMachine,
                          size: 14,
                          color: scheme.onPrimaryContainer,
                        ),
                        const SizedBox(width: 6),
                        Text(
                          'LaundryLog',
                          style: TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w700,
                            color: scheme.onPrimaryContainer,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const Spacer(),
                  if (!isLast)
                    TextButton(
                      onPressed: widget.onFinish,
                      child: const Text('Skip'),
                    ),
                ],
              ),
            ),
            Expanded(
              child: PageView.builder(
                controller: _controller,
                itemCount: _pages.length,
                onPageChanged: (index) => setState(() => _pageIndex = index),
                itemBuilder: (context, index) {
                  return _OnboardingSlide(
                    data: _pages[index],
                    index: index,
                  );
                },
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(24, 8, 24, 28),
              child: Column(
                children: [
                  Semantics(
                    label: 'Onboarding step ${_pageIndex + 1} of ${_pages.length}',
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        for (var i = 0; i < _pages.length; i++)
                          AnimatedContainer(
                            duration: Motion.of(context, Motion.fast),
                            margin: const EdgeInsets.symmetric(horizontal: 4),
                            height: 8,
                            width: i == _pageIndex ? 26 : 8,
                            decoration: BoxDecoration(
                              color: i == _pageIndex
                                  ? scheme.primary
                                  : scheme.outlineVariant,
                              borderRadius: BorderRadius.circular(99),
                            ),
                          ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 22),
                  PressScale(
                    onTap: _next,
                    pressedScale: 0.97,
                    child: SizedBox(
                      width: double.infinity,
                      child: FilledButton.icon(
                        onPressed: _next,
                        icon: Icon(
                          isLast
                              ? PhosphorIconsBold.check
                              : PhosphorIconsBold.arrowRight,
                          size: 18,
                        ),
                        label: Text(isLast ? 'Get started' : 'Continue'),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _OnboardingPageData {
  const _OnboardingPageData({
    required this.icon,
    required this.accentIcon,
    required this.secondaryIcon,
    required this.title,
    required this.subtitle,
    required this.stepLabel,
  });

  final IconData icon;
  final IconData accentIcon;
  final IconData secondaryIcon;
  final String title;
  final String subtitle;
  final String stepLabel;
}

class _OnboardingSlide extends StatelessWidget {
  const _OnboardingSlide({
    required this.data,
    required this.index,
  });

  final _OnboardingPageData data;
  final int index;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final colors = LaundryColors.of(context);
    final reduced = Motion.isReduced(context);

    final accentColors = [scheme.primary, colors.washing, colors.ready];
    final tone = accentColors[index % accentColors.length];

    Widget art = SizedBox(
      width: 240,
      height: 220,
      child: Stack(
        alignment: Alignment.center,
        children: [
          Container(
            width: 196,
            height: 196,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: tone.withValues(alpha: 0.10),
            ),
          ),
          Container(
            width: 126,
            height: 126,
            decoration: BoxDecoration(
              color: scheme.surface,
              borderRadius: BorderRadius.circular(32),
              border: Border.all(color: colors.cardBorder, width: 1.4),
              boxShadow: [
                BoxShadow(
                  color: tone.withValues(alpha: 0.16),
                  blurRadius: 28,
                  offset: const Offset(0, 12),
                ),
              ],
            ),
            child: Center(
              child: Icon(data.icon, size: 58, color: tone),
            ),
          ),
          Positioned(
            top: 22,
            right: 26,
            child: _FloatingIconPill(
              icon: data.accentIcon,
              color: scheme.primary,
            ),
          ),
          Positioned(
            bottom: 24,
            left: 24,
            child: _FloatingIconPill(
              icon: data.secondaryIcon,
              color: colors.ready,
            ),
          ),
        ],
      ),
    );

    if (!reduced) {
      art = art
          .animate()
          .fadeIn(duration: Motion.standard)
          .scale(
            begin: const Offset(0.9, 0.9),
            end: const Offset(1, 1),
            duration: Motion.emphasized,
            curve: Curves.easeOutBack,
          );
    }

    Widget copy = Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(
          data.title,
          textAlign: TextAlign.center,
          style: theme.textTheme.headlineSmall?.copyWith(
            fontWeight: FontWeight.w800,
            letterSpacing: -0.4,
          ),
        ),
        const SizedBox(height: 12),
        ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 320),
          child: Text(
            data.subtitle,
            textAlign: TextAlign.center,
            style: theme.textTheme.bodyLarge?.copyWith(
              color: scheme.onSurfaceVariant,
              height: 1.5,
            ),
          ),
        ),
      ],
    );

    if (!reduced) {
      copy = copy
          .animate()
          .fadeIn(delay: 90.ms, duration: Motion.standard)
          .slideY(begin: 0.08, end: 0, duration: Motion.standard);
    }

    return Center(
      child: SingleChildScrollView(
        padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            art,
            const SizedBox(height: 24),
            copy,
          ],
        ),
      ),
    );
  }
}

class _FloatingIconPill extends StatelessWidget {
  const _FloatingIconPill({required this.icon, required this.color});

  final IconData icon;
  final Color color;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final colors = LaundryColors.of(context);
    return Container(
      width: 46,
      height: 46,
      decoration: BoxDecoration(
        color: scheme.surface,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: colors.cardBorder),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.06),
            blurRadius: 12,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Icon(icon, size: 22, color: color),
    );
  }
}
