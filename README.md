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
