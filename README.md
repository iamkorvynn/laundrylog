# LaundryLog

A Material 3 hostel laundry bag tracker built with Flutter. Track drop-offs, garment counts and colours, wash pipeline stages, pickup reminders, monthly spend, and turnaround times — 100% offline in local SQLite.

LaundryLog intentionally starts completely empty with no demo, seed, or sample records.

## Features

- **Bag & Batch Tracking**: Create laundry bags with tag/code, label, optional vendor/dhobi name, drop-off date, expected return date, cost, notes, and reminder schedule.
- **Garment Item List**: Add, edit, and remove items per bag with garment type chips, quantity steppers, colour swatches, and optional care notes.
- **Status Pipeline**: Move each bag through `Queued → Washing → Ready → Collected` via quick card actions, detail buttons, or the interactive pipeline stepper.
- **Overdue Highlighting**: Calendar-day overdue detection highlights late active bags with pulsing overdue badges, warning banners, and an `Overdue` filter chip.
- **Local Pickup Reminders**: Scheduled notifications on expected return dates via `flutter_local_notifications` with global enable/disable, default reminder time, and test notification support.
- **History Archive**: Collected bags grouped by month with bag counts and spend totals, plus one-tap **Re-wash** duplication.
- **Search, Filter & Sort**: Filter active bags by stage or overdue status, filter history by date window (`All time`, `This month`, `Last month`, `Last 90 days`), search across tags/titles/items/colours/vendors/notes, and sort with a spring-animated sheet.
- **Stats & Analytics**: Monthly bag count and month-over-month delta, average turnaround days, spend this month, total spend, interactive 6-month spend bar chart, pipeline donut chart, top garment types, top colours, and cost per bag/item.
- **Settings**: Light/Dark/System theme modes with animated cross-fade, 6 curated accent palettes, currency selection (`₹`, `$`, `€`, `£`), default turnaround days, default vendor, reminder defaults, replay onboarding, and double-confirmed data wipe.
- **Safety & Ergonomics**: Form validation with shake feedback, confirmation dialogs on delete, undo snackbars after deleting a bag, and no `Form` nested inside a `ListView`.

## Screens

1. **SplashScreen**: Branded launch screen displaying the LaundryLog washing-machine emblem, title, and tagline while SQLite and notifications initialize.
2. **OnboardingScreen**: 3-page skippable first-launch walkthrough introducing bag tracking, pickup reminders, and spend/turnaround analytics.
3. **AppShell**: Material 3 bottom `NavigationBar` hosting **Bags**, **History**, **Stats**, and **Settings** with a contextual extended **New bag** FAB (shown on Bags and History).
4. **BagsScreen**: Active laundry dashboard with summary metric tiles (Active, Ready, Overdue, This month), live search, horizontal status/overdue filter chips, sort sheet, pull-to-refresh, swipe-to-delete with undo, and skeleton shimmer loading state.
5. **BagFormScreen**: Create/edit bag form (`Form` inside `SingleChildScrollView`) with turnaround presets (`+1` to `+7` days), pipeline stage chips, dynamic garment list backed by a spring bottom sheet, reminder switch/time picker, and notes.
6. **BagDetailScreen**: Full bag inspection with overdue alert banner, interactive pipeline stepper, next-stage action button, dates/turnaround/reminder breakdown, garment list with average cost per item, notes, chronological status history timeline, duplicate, edit, and delete with undo.
7. **HistoryScreen**: Monthly grouped archive of collected bags with search, date-range filters, sorting, and one-tap **Re-wash** duplication.
8. **StatsScreen**: 2×2 animated metric grid, interactive 6-month spend bar chart, pipeline breakdown donut chart with animated progress bars, most washed items, top garment colours, and unit cost summary.
9. **SettingsScreen**: Persisted appearance, defaults, reminders, local storage summary, replay onboarding, and double-confirmed clear-all action.

## Animations Per Screen

All motion respects `MediaQuery.disableAnimations` (reduced motion) via `lib/core/motion.dart` and gates infinite ambient loops with `Motion.allowLoops(context)` so widget tests using `pumpAndSettle()` never hang.

| Screen / Shell | Animations |
| --- | --- |
| **Root / Theme (`LaundryLogApp`)** | `AnimatedSwitcher` fade between Splash, Onboarding, and `AppShell`; Material 3 light/dark & accent cross-fade (`themeAnimationDuration: 350ms`). |
| **SplashScreen** | Spring scale-in (`easeOutBack`) + fade on emblem, staggered fade + vertical slide on title and tagline via `flutter_animate`. |
| **OnboardingScreen** | Smooth `PageView` transitions, animated pill page indicators (`AnimatedContainer`), spring scale-in illustration art, staggered copy fade/slide, and tactile `PressScale` CTA. |
| **AppShell** | Fade-through + subtle horizontal slide (`AnimatedSwitcher`) across tabs; spring `AnimatedScale` show/hide on the extended **New bag** FAB; `LaundryPageRoute` fade+slide navigation transitions. |
| **BagsScreen** | `SkeletonShimmerList` sweep while loading (loop-gated), staggered card fade+slide entrances (`flutter_animate`), `AnimatedIntCounter` and `AnimatedCurrencyCounter` summary tiles, pulsing `OverdueBadge` dot (loop-gated), `CompactPipelineBar` fill transitions, tactile `PressScale` cards/buttons, `AnimatedEmptyState` with gentle float (loop-gated), and spring-animated sort sheet/confirm dialogs. |
| **BagFormScreen** | Fullscreen dialog slide-up route (`LaundryPageRoute`), spring bottom sheet (`showSpringModalBottomSheet`) for garment item editing, `PressScale` date tiles and colour chips, `AnimatedContainer` swatch selection, and finite horizontal `ShakeOnTrigger` on validation errors. |
| **BagDetailScreen** | Staggered card fade+slide entrances (`flutter_animate`), interactive `StatusPipelineStepper` node size/colour/shadow transitions with `AnimatedSwitcher` checkmark icons, spring confirm dialog on delete, and animated feedback snackbars. |
| **HistoryScreen** | Staggered fade+slide entrances on monthly bag cards, `AnimatedEmptyState` for empty/filtered views, spring sort sheet, and `LaundryPageRoute` detail push. |
| **StatsScreen** | Staggered section fade+slide entrances, `AnimatedIntCounter`, `AnimatedDecimalCounter`, and `AnimatedCurrencyCounter` KPIs, custom-painted `MonthlySpendBarChart` bars animating up with `AnimatedSwitcher` detail header on tap, animated `StatusDonutChart` sweep ring, and `AnimatedProgressBar` breakdowns. |
| **SettingsScreen** | `AnimatedContainer` selection pills on accent swatches with `PressScale`, `AnimatedSwitcher` scale+fade on default turnaround day counter, smooth theme cross-fade on Light/Dark/System change, and spring-animated double-confirmation dialogs for clearing local data. |

## Icons & Accessibility

- **Single Icon Set (Phosphor Icons)**: Bundled TTF fonts (`Phosphor.ttf`, `Phosphor-Fill.ttf`, `Phosphor-Bold.ttf`) with direct `const IconData` declarations in `lib/core/phosphor_icons.dart` for reliable compilation on modern Flutter SDKs.
- **Reduced Motion**: Every duration resolves via `Motion.of(context, duration)` and ambient loops (shimmer, overdue pulse, empty-state float) disable automatically when `disableAnimations` is active.
- **Screen Reader Semantics**: Descriptive `Semantics` labels cover status badges, overdue indicators, colour swatches, donut/bar charts, interactive pipeline nodes, month headers, quantity steppers, progress bars, loading skeletons, snackbar live regions, and dialogs.
- **Responsive Narrow Viewports**: Compact `360×640` overflow regression tests verify layouts adapt cleanly on small Android screens.

## Local SQLite Schema

Stored entirely on-device in `laundrylog.db` (version 1) with `PRAGMA foreign_keys = ON` and `ON DELETE CASCADE`:

- `bags`: `id`, `bag_code`, `title`, `vendor_name`, `drop_off_date`, `expected_return_date`, `collected_date`, `status`, `cost`, `notes`, `reminder_enabled`, `reminder_time`, `created_at`, `updated_at`
- `bag_items`: `id`, `bag_id` (FK → `bags.id`), `item_type`, `count`, `color`, `notes`
- `status_history`: `id`, `bag_id` (FK → `bags.id`), `from_status`, `to_status`, `changed_at`
- `app_settings`: `key` (PK), `value`

Indexes on `bags(status)`, `bags(drop_off_date)`, `bag_items(bag_id)`, and `status_history(bag_id)` keep filtering and history loading fast.

## Project Structure

```text
lib/
  main.dart                 # Wires SQLite repository and notification service
  app.dart                  # LaundryLogApp root with animated theme cross-fade
  core/                     # Motion, Phosphor icons, validators, formatters, filter, stats
  data/                     # DatabaseHelper and transactional SqliteLaundryRepository
  models/                   # LaundryStatus, BagItem, LaundryBag, StatusHistoryEntry, AppSettings, catalog
  screens/                  # Splash, Onboarding, AppShell, Bags, BagForm, BagDetail, History, Stats, Settings
  services/                 # PickupReminderService and LocalNotificationService
  state/                    # AppController (ChangeNotifier) with undo and reminder sync
  theme/                    # Material 3 AppTheme and LaundryColors extension
  widgets/                  # Animated counters, charts, badges, pipeline, shimmer, sheets, dialogs, cards
test/
  core/ data/ helpers/ models/ screens/ services/ state/ theme/ widgets/
```

## Getting Started

### Prerequisites

- Flutter SDK (with Dart `^3.14.0`)
- Android SDK & JDK 17 for Android builds

### Run Locally

```bash
flutter pub get
flutter run
```

## Quality Checks & Tests

```bash
flutter analyze
flutter test
```

The test suite includes 500+ unit, SQLite integration (`sqflite_common_ffi`), controller, accessibility semantics, dark-mode, compact-viewport, widget, and end-to-end journey tests.

## Building a Release APK

```bash
JAVA_HOME=~/workspace/android-sdk/jdk17 \
JAVA_TOOL_OPTIONS=-Djava.net.preferIPv4Stack=true \
GRADLE_USER_HOME=~/workspace/overnight-8-apps/.gradle-home \
flutter build apk --release
```

Output APK: `build/app/outputs/flutter-apk/app-release.apk`

Android manifest includes `INTERNET`, `VIBRATE`, `POST_NOTIFICATIONS`, and `RECEIVE_BOOT_COMPLETED` along with scheduled notification receivers and core library desugaring for `flutter_local_notifications`.

## Privacy

LaundryLog is strictly offline-first. No accounts, analytics SDKs, or cloud servers are used — all bags, items, history, and preferences live locally in SQLite on your device.
