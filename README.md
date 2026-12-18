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
