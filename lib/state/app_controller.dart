import 'package:material_ui/material_ui.dart';
import '../core/bag_filter.dart';
import '../core/formatters.dart';
import '../core/stats_calculator.dart';
import '../data/laundry_repository.dart';
import '../models/app_settings.dart';
import '../models/laundry_bag.dart';
import '../models/laundry_status.dart';
import '../services/notification_service.dart';

/// Central state controller for LaundryLog.
class AppController extends ChangeNotifier {
  AppController({
    required this._repository,
    PickupReminderService? reminders,
    DateTime Function()? clock,
  })  : _reminders = reminders ?? const NoopReminderService(),
        _clock = clock ?? DateTime.now;

  final LaundryRepository _repository;
  final PickupReminderService _reminders;
  final DateTime Function() _clock;

  bool _isLoading = true;
  bool _initialized = false;
  String? _errorMessage;

  AppSettings _settings = const AppSettings();
  List<LaundryBag> _bags = const [];

  // Bags screen filters
  String _activeSearchQuery = '';
  BagStatusFilter _activeStatusFilter = BagStatusFilter.all;
  BagSortOption _activeSort = BagSortOption.dueSoonest;

  // History screen filters
  String _historySearchQuery = '';
  BagDateFilter _historyDateFilter = BagDateFilter.allTime;
  BagSortOption _historySort = BagSortOption.newestDropOff;

  bool get isLoading => _isLoading;
  bool get initialized => _initialized;
  String? get errorMessage => _errorMessage;
  AppSettings get settings => _settings;
  List<LaundryBag> get allBags => List.unmodifiable(_bags);
  DateTime get now => _clock();

  String get activeSearchQuery => _activeSearchQuery;
  BagStatusFilter get activeStatusFilter => _activeStatusFilter;
  BagSortOption get activeSort => _activeSort;

  String get historySearchQuery => _historySearchQuery;
  BagDateFilter get historyDateFilter => _historyDateFilter;
  BagSortOption get historySort => _historySort;

  /// Filtered & sorted bags for the active Bags tab.
  List<LaundryBag> get filteredActiveBags => BagQueryEngine.apply(
        bags: _bags,
        now: now,
        query: _activeSearchQuery,
        statusFilter: _activeStatusFilter,
        sort: _activeSort,
        activeOnly: true,
      );

  /// Filtered & sorted past (collected) bags for the History tab.
  List<LaundryBag> get filteredHistoryBags => BagQueryEngine.apply(
        bags: _bags,
        now: now,
        query: _historySearchQuery,
        statusFilter: BagStatusFilter.collected,
        dateFilter: _historyDateFilter,
        sort: _historySort,
      );

  /// Live computed analytics across all stored bags.
  LaundryStats get stats => LaundryStatsCalculator.compute(_bags, now: now);

  /// Suggests the next unused sequential bag tag code.
  String nextSuggestedBagCode() => LaundryFormatters.suggestBagCode(
        _bags.length,
        usedCodes: _bags.map((b) => b.bagCode),
      );

  /// Finds a bag by database id, or `null` if missing.
  LaundryBag? bagById(int id) {
    for (final bag in _bags) {
      if (bag.id == id) return bag;
    }
    return null;
  }

  /// Loads persisted settings and bags from SQLite.
  Future<void> initialize() async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();
    try {
      await _reminders.initialize();
      final loadedSettings = await _repository.loadSettings();
      final loadedBags = await _repository.loadAllBags();
      _settings = loadedSettings;
      _bags = loadedBags;
      _initialized = true;
    } catch (e) {
      _errorMessage = 'Could not load laundry data: $e';
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  /// Refreshes bag list from SQLite.
  Future<void> refresh() async {
    try {
      _bags = await _repository.loadAllBags();
      _errorMessage = null;
      notifyListeners();
    } catch (e) {
      _errorMessage = 'Could not refresh bags: $e';
      notifyListeners();
    }
  }

  // --- Filter & sort mutators ---

  void setActiveSearch(String query) {
    if (_activeSearchQuery == query) return;
    _activeSearchQuery = query;
    notifyListeners();
  }

  void setActiveStatusFilter(BagStatusFilter filter) {
    if (_activeStatusFilter == filter) return;
    _activeStatusFilter = filter;
    notifyListeners();
  }

  void setActiveSort(BagSortOption sort) {
    if (_activeSort == sort) return;
    _activeSort = sort;
    notifyListeners();
  }

  void resetActiveFilters() {
    _activeSearchQuery = '';
    _activeStatusFilter = BagStatusFilter.all;
    _activeSort = BagSortOption.dueSoonest;
    notifyListeners();
  }

  void setHistorySearch(String query) {
    if (_historySearchQuery == query) return;
    _historySearchQuery = query;
    notifyListeners();
  }

  void setHistoryDateFilter(BagDateFilter filter) {
    if (_historyDateFilter == filter) return;
    _historyDateFilter = filter;
    notifyListeners();
  }

  void setHistorySort(BagSortOption sort) {
    if (_historySort == sort) return;
    _historySort = sort;
    notifyListeners();
  }

  void resetHistoryFilters() {
    _historySearchQuery = '';
    _historyDateFilter = BagDateFilter.allTime;
    _historySort = BagSortOption.newestDropOff;
    notifyListeners();
  }

  // --- Bag CRUD ---

  Future<LaundryBag> addBag(LaundryBag bag) async {
    final current = now;
    final created = await _repository.insertBag(
      bag.copyWith(createdAt: current, updatedAt: current),
    );
    _bags = [created, ..._bags];
    await _reminders.scheduleForBag(
      created,
      globalEnabled: _settings.notificationsEnabled,
      now: current,
    );
    notifyListeners();
    return created;
  }

  Future<LaundryBag> updateBag(LaundryBag bag) async {
    final current = now;
    final updated = await _repository.updateBag(
      bag.copyWith(updatedAt: current),
    );
    _bags = _bags.map((b) => b.id == updated.id ? updated : b).toList();
    await _reminders.scheduleForBag(
      updated,
      globalEnabled: _settings.notificationsEnabled,
      now: current,
    );
    notifyListeners();
    return updated;
  }

  Future<LaundryBag> setBagStatus(int bagId, LaundryStatus newStatus) async {
    final current = now;
    final updated = await _repository.updateStatus(
      bagId,
      newStatus,
      changedAt: current,
    );
    _bags = _bags.map((b) => b.id == updated.id ? updated : b).toList();
    await _reminders.scheduleForBag(
      updated,
      globalEnabled: _settings.notificationsEnabled,
      now: current,
    );
    notifyListeners();
    return updated;
  }

  Future<LaundryBag?> advanceBagStatus(int bagId) async {
    final bag = bagById(bagId);
    final next = bag?.status.next;
    if (bag == null || next == null) return null;
    return setBagStatus(bagId, next);
  }

  Future<LaundryBag?> deleteBag(int bagId) async {
    final snapshot = bagById(bagId);
    if (snapshot == null) return null;
    await _repository.deleteBag(bagId);
    await _reminders.cancelForBag(bagId);
    _bags = _bags.where((b) => b.id != bagId).toList();
    notifyListeners();
    return snapshot;
  }

  Future<LaundryBag> restoreBag(LaundryBag snapshot) async {
    final restored = await _repository.restoreBag(snapshot);
    _bags = [restored, ..._bags.where((b) => b.id != restored.id)];
    await _reminders.scheduleForBag(
      restored,
      globalEnabled: _settings.notificationsEnabled,
      now: now,
    );
    notifyListeners();
    return restored;
  }

  Future<LaundryBag> duplicateBag(LaundryBag source) async {
    final draft = source.duplicateAsNew(
      newBagCode: nextSuggestedBagCode(),
      now: now,
      turnaroundDays: _settings.defaultTurnaroundDays,
      reminderHour: _settings.reminderHour,
      reminderMinute: _settings.reminderMinute,
    );
    return addBag(draft);
  }

  Future<void> clearAllBags() async {
    await _repository.clearAllBags();
    await _reminders.cancelAll();
    _bags = const [];
    notifyListeners();
  }

  // --- Settings persistence ---

  Future<void> completeOnboarding() async {
    final next = _settings.copyWith(onboardingCompleted: true);
    _settings = next;
    await _repository.setSetting('onboarding_completed', 'true');
    notifyListeners();
  }

  Future<void> replayOnboarding() async {
    final next = _settings.copyWith(onboardingCompleted: false);
    _settings = next;
    await _repository.setSetting('onboarding_completed', 'false');
    notifyListeners();
  }

  Future<void> setThemeMode(ThemeMode mode) async {
    final next = _settings.copyWith(themeMode: mode);
    _settings = next;
    await _repository.setSetting('theme_mode', mode.name);
    notifyListeners();
  }

  Future<void> setAccentKey(String accentKey) async {
    final resolved = AccentPalette.fromKey(accentKey).key;
    final next = _settings.copyWith(accentKey: resolved);
    _settings = next;
    await _repository.setSetting('accent_color', resolved);
    notifyListeners();
  }

  Future<void> setCurrencySymbol(String symbol) async {
    final resolved = CurrencyOption.fromSymbol(symbol).symbol;
    final next = _settings.copyWith(currencySymbol: resolved);
    _settings = next;
    await _repository.setSetting('currency_symbol', resolved);
    notifyListeners();
  }

  Future<void> setDefaultTurnaroundDays(int days) async {
    final clamped = days.clamp(1, 30);
    final next = _settings.copyWith(defaultTurnaroundDays: clamped);
    _settings = next;
    await _repository.setSetting('default_turnaround_days', clamped.toString());
    notifyListeners();
  }

  Future<void> setDefaultVendor(String vendor) async {
    final trimmed = vendor.trim();
    final next = _settings.copyWith(defaultVendor: trimmed);
    _settings = next;
    await _repository.setSetting('default_vendor', trimmed);
    notifyListeners();
  }

  Future<void> setNotificationsEnabled(bool enabled) async {
    if (enabled) {
      await _reminders.requestPermission();
    }
    final next = _settings.copyWith(notificationsEnabled: enabled);
    _settings = next;
    await _repository.setSetting('notifications_enabled', enabled ? 'true' : 'false');
    if (!enabled) {
      await _reminders.cancelAll();
    } else {
      final current = now;
      for (final bag in _bags) {
        await _reminders.scheduleForBag(bag, globalEnabled: true, now: current);
      }
    }
    notifyListeners();
  }

  Future<void> setDefaultReminderTime(TimeOfDay time) async {
    final next = _settings.copyWith(
      reminderHour: time.hour,
      reminderMinute: time.minute,
    );
    _settings = next;
    await _repository.saveSettings(next);
    notifyListeners();
  }

  Future<void> sendTestReminder() async {
    await _reminders.requestPermission();
    await _reminders.showTestNotification();
  }

  void clearError() {
    if (_errorMessage == null) return;
    _errorMessage = null;
    notifyListeners();
  }
}
