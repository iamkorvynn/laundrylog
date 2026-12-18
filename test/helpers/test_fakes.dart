import 'package:laundrylog/app.dart';
import 'package:laundrylog/core/motion.dart';
import 'package:laundrylog/data/laundry_repository.dart';
import 'package:laundrylog/models/app_settings.dart';
import 'package:laundrylog/models/bag_item.dart';
import 'package:laundrylog/models/laundry_bag.dart';
import 'package:laundrylog/models/laundry_status.dart';
import 'package:laundrylog/models/status_history_entry.dart';
import 'package:laundrylog/services/notification_service.dart';
import 'package:laundrylog/state/app_controller.dart';
import 'package:laundrylog/theme/app_theme.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

/// Fixed reference clock for deterministic unit and widget tests.
final DateTime kTestNow = DateTime(2026, 12, 18, 10, 30);

/// Creates a [BagItem] with sensible defaults for tests.
BagItem makeItem({
  int? id,
  int? bagId,
  String itemType = 'Shirt',
  int count = 2,
  String color = 'White',
  String? notes,
}) {
  return BagItem(
    id: id,
    bagId: bagId,
    itemType: itemType,
    count: count,
    color: color,
    notes: notes,
  );
}

/// Creates a [LaundryBag] with sensible defaults for tests.
LaundryBag makeBag({
  int? id,
  String bagCode = 'BAG-001',
  String title = 'Weekly Wash',
  String? vendorName = 'Block B Dhobi',
  DateTime? dropOffDate,
  DateTime? expectedReturnDate,
  DateTime? collectedDate,
  LaundryStatus status = LaundryStatus.queued,
  double cost = 120.0,
  String? notes,
  bool reminderEnabled = true,
  DateTime? reminderTime,
  DateTime? createdAt,
  DateTime? updatedAt,
  List<BagItem>? items,
  List<StatusHistoryEntry>? history,
}) {
  final drop = dropOffDate ?? DateTime(2026, 12, 17);
  final due = expectedReturnDate ?? DateTime(2026, 12, 19);
  final created = createdAt ?? drop;
  return LaundryBag(
    id: id,
    bagCode: bagCode,
    title: title,
    vendorName: vendorName,
    dropOffDate: drop,
    expectedReturnDate: due,
    collectedDate: collectedDate,
    status: status,
    cost: cost,
    notes: notes,
    reminderEnabled: reminderEnabled,
    reminderTime: reminderTime ?? DateTime(due.year, due.month, due.day, 9, 0),
    createdAt: created,
    updatedAt: updatedAt ?? created,
    items: items ?? [makeItem()],
    history: history ?? const [],
  );
}

/// In-memory fake repository implementing [LaundryRepository].
class InMemoryLaundryRepository implements LaundryRepository {
  InMemoryLaundryRepository({
    List<LaundryBag>? initialBags,
    AppSettings initialSettings = const AppSettings(),
  }) : _settings = initialSettings {
    if (initialBags != null) {
      for (final bag in initialBags) {
        final assignedId = bag.id ?? _nextBagId++;
        if (assignedId >= _nextBagId) _nextBagId = assignedId + 1;
        _bags[assignedId] = bag.copyWith(id: assignedId);
      }
    }
  }

  final Map<int, LaundryBag> _bags = {};
  AppSettings _settings;
  int _nextBagId = 1;
  int _nextItemId = 1;
  bool shouldThrowOnLoad = false;
  bool shouldThrowOnSave = false;
  bool closed = false;

  @override
  Future<List<LaundryBag>> loadAllBags() async {
    if (shouldThrowOnLoad) throw StateError('Simulated load failure');
    final list = _bags.values.toList()
      ..sort((a, b) => b.dropOffDate.compareTo(a.dropOffDate));
    return list;
  }

  @override
  Future<LaundryBag?> loadBagById(int id) async => _bags[id];

  @override
  Future<LaundryBag> insertBag(LaundryBag bag) async {
    if (shouldThrowOnSave) throw StateError('Simulated insert failure');
    final id = _nextBagId++;
    final items = bag.items
        .map((i) => i.copyWith(id: _nextItemId++, bagId: id))
        .toList();
    final history = bag.history.isNotEmpty
        ? bag.history.map((h) => StatusHistoryEntry(
              bagId: id,
              fromStatus: h.fromStatus,
              toStatus: h.toStatus,
              changedAt: h.changedAt,
            )).toList()
        : [
            StatusHistoryEntry(
              bagId: id,
              fromStatus: null,
              toStatus: bag.status,
              changedAt: bag.createdAt,
            ),
          ];
    final stored = bag.copyWith(id: id, items: items, history: history);
    _bags[id] = stored;
    return stored;
  }

  @override
  Future<LaundryBag> updateBag(LaundryBag bag) async {
    if (shouldThrowOnSave) throw StateError('Simulated update failure');
    final id = bag.id;
    if (id == null || !_bags.containsKey(id)) {
      throw StateError('Bag #$id not found');
    }
    final prev = _bags[id]!;
    final history = List<StatusHistoryEntry>.from(prev.history);
    if (prev.status != bag.status) {
      history.add(StatusHistoryEntry(
        bagId: id,
        fromStatus: prev.status,
        toStatus: bag.status,
        changedAt: bag.updatedAt,
      ));
    }
    final items = bag.items
        .map((i) => i.copyWith(id: i.id ?? _nextItemId++, bagId: id))
        .toList();
    final updated = bag.copyWith(items: items, history: history);
    _bags[id] = updated;
    return updated;
  }

  @override
  Future<LaundryBag> updateStatus(
    int bagId,
    LaundryStatus newStatus, {
    required DateTime changedAt,
  }) async {
    final prev = _bags[bagId];
    if (prev == null) throw StateError('Bag #$bagId not found');
    if (prev.status == newStatus) return prev;
    final history = List<StatusHistoryEntry>.from(prev.history)
      ..add(StatusHistoryEntry(
        bagId: bagId,
        fromStatus: prev.status,
        toStatus: newStatus,
        changedAt: changedAt,
      ));
    final updated = prev.copyWith(
      status: newStatus,
      collectedDate: newStatus == LaundryStatus.collected ? changedAt : null,
      clearCollectedDate: newStatus != LaundryStatus.collected,
      updatedAt: changedAt,
      history: history,
    );
    _bags[bagId] = updated;
    return updated;
  }

  @override
  Future<void> deleteBag(int id) async {
    _bags.remove(id);
  }

  @override
  Future<LaundryBag> restoreBag(LaundryBag snapshot) async {
    final id = snapshot.id ?? _nextBagId++;
    if (id >= _nextBagId) _nextBagId = id + 1;
    final stored = snapshot.copyWith(id: id);
    _bags[id] = stored;
    return stored;
  }

  @override
  Future<void> clearAllBags() async {
    _bags.clear();
  }

  @override
  Future<AppSettings> loadSettings() async {
    if (shouldThrowOnLoad) throw StateError('Simulated settings failure');
    return _settings;
  }

  @override
  Future<void> saveSettings(AppSettings settings) async {
    _settings = settings;
  }

  @override
  Future<void> setSetting(String key, String value) async {
    final map = _settings.toEntries()..[key] = value;
    _settings = AppSettings.fromEntries(map);
  }

  @override
  Future<void> close() async {
    closed = true;
  }
}

/// Fake reminder service recording all calls for assertions.
class RecordingReminderService implements PickupReminderService {
  int initCalls = 0;
  int permissionCalls = 0;
  int cancelAllCalls = 0;
  int testNotificationCalls = 0;
  bool grantPermission = true;
  final List<int> scheduledBagIds = [];
  final List<int> canceledBagIds = [];

  @override
  Future<void> initialize() async {
    initCalls++;
  }

  @override
  Future<bool> requestPermission() async {
    permissionCalls++;
    return grantPermission;
  }

  @override
  Future<void> scheduleForBag(
    LaundryBag bag, {
    required bool globalEnabled,
    DateTime? now,
  }) async {
    if (bag.id == null) return;
    final current = now ?? DateTime.now();
    if (!globalEnabled ||
        !bag.reminderEnabled ||
        bag.status == LaundryStatus.collected ||
        bag.reminderTime == null ||
        !bag.reminderTime!.isAfter(current)) {
      canceledBagIds.add(bag.id!);
      return;
    }
    scheduledBagIds.add(bag.id!);
  }

  @override
  Future<void> cancelForBag(int bagId) async {
    canceledBagIds.add(bagId);
  }

  @override
  Future<void> cancelAll() async {
    cancelAllCalls++;
  }

  @override
  Future<void> showTestNotification() async {
    testNotificationCalls++;
  }
}

/// Wraps a widget under test in MaterialApp with LaundryLog theme and test size.
Widget wrapWithApp(
  Widget child, {
  Brightness brightness = Brightness.light,
  AccentPalette accent = AccentPalette.oceanTeal,
  bool disableAnimations = false,
}) {
  return MediaQuery(
    data: MediaQueryData(
      size: const Size(430, 932),
      disableAnimations: disableAnimations,
    ),
    child: MaterialApp(
      theme: brightness == Brightness.light
          ? AppTheme.light(accent)
          : AppTheme.dark(accent),
      home: child,
    ),
  );
}

/// Pumps the full [LaundryLogApp] with ambient loops disabled for tests.
Future<AppController> pumpLaundryApp(
  WidgetTester tester, {
  List<LaundryBag>? bags,
  AppSettings settings = const AppSettings(onboardingCompleted: true),
  bool disableAnimations = false,
  DateTime? now,
}) async {
  Motion.disableAmbientLoops = true;
  final repo = InMemoryLaundryRepository(
    initialBags: bags,
    initialSettings: settings,
  );
  final reminders = RecordingReminderService();
  final controller = AppController(
    repository: repo,
    reminders: reminders,
    clock: () => now ?? kTestNow,
  );
  await controller.initialize();
  await tester.pumpWidget(
    MediaQuery(
      data: MediaQueryData(
        size: const Size(430, 932),
        disableAnimations: disableAnimations,
      ),
      child: LaundryLogApp(
        controller: controller,
        splashDuration: Duration.zero,
      ),
    ),
  );
  await tester.pumpAndSettle();
  return controller;
}
