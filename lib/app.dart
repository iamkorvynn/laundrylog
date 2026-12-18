import 'package:material_ui/material_ui.dart';
import 'core/motion.dart';
import 'screens/app_shell.dart';
import 'screens/onboarding_screen.dart';
import 'screens/splash_screen.dart';
import 'state/app_controller.dart';
import 'theme/app_theme.dart';

/// Root widget wiring animated Material 3 themes and screen flow.
class LaundryLogApp extends StatefulWidget {
  const LaundryLogApp({
    super.key,
    required this.controller,
    this.splashDuration = const Duration(milliseconds: 650),
  });

  final AppController controller;
  final Duration splashDuration;

  @override
  State<LaundryLogApp> createState() => _LaundryLogAppState();
}

class _LaundryLogAppState extends State<LaundryLogApp> {
  bool _splashComplete = false;

  @override
  void initState() {
    super.initState();
    _boot();
  }

  Future<void> _boot() async {
    final delay = widget.splashDuration;
    final futures = <Future<void>>[
      if (!widget.controller.initialized) widget.controller.initialize(),
      if (delay > Duration.zero) Future<void>.delayed(delay),
    ];
    await Future.wait(futures);
    if (!mounted) return;
    setState(() => _splashComplete = true);
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: widget.controller,
      builder: (context, _) {
        final settings = widget.controller.settings;
        final accent = settings.accent;

        Widget home;
        if (!_splashComplete || !widget.controller.initialized) {
          home = const SplashScreen(key: ValueKey('splash'));
        } else if (!settings.onboardingCompleted) {
          home = OnboardingScreen(
            key: const ValueKey('onboarding'),
            onFinish: widget.controller.completeOnboarding,
          );
        } else {
          home = AppShell(
            key: const ValueKey('shell'),
            controller: widget.controller,
          );
        }

        return MaterialApp(
          title: 'LaundryLog',
          debugShowCheckedModeBanner: false,
          themeMode: settings.themeMode,
          theme: AppTheme.light(accent),
          darkTheme: AppTheme.dark(accent),
          themeAnimationDuration: Motion.themeCrossFade,
          themeAnimationCurve: Motion.easeInOut,
          home: AnimatedSwitcher(
            duration: Motion.standard,
            switchInCurve: Motion.easeOut,
            switchOutCurve: Curves.easeInCubic,
            child: home,
          ),
        );
      },
    );
  }
}
