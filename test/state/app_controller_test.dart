import 'package:flutter_test/flutter_test.dart';
import 'package:laundrylog/core/bag_filter.dart';
import 'package:laundrylog/models/laundry_status.dart';
import 'package:laundrylog/state/app_controller.dart';
import 'package:material_ui/material_ui.dart';

import '../helpers/test_fakes.dart';

void main() {
  late InMemoryLaundryRepository repo;
  late RecordingReminderService reminders;
  late AppController controller;

  setUp(() {
    repo = InMemoryLaundryRepository();
    reminders = RecordingReminderService();
    controller = AppController(
      repository: repo,
      reminders: reminders,
      clock: () => kTestNow,
    );
  });

  group('AppController lifecycle and errors', () {
    test('initializes empty and invokes reminders.initialize', () async {
      expect(controller.isLoading, isTrue);
      expect(controller.initialized, isFalse);

      await controller.initialize();
      expect(controller.isLoading, isFalse);
      expect(controller.initialized, isTrue);
      expect(controller.allBags, isEmpty);
      expect(controller.errorMessage, isNull);
      expect(reminders.initCalls, 1);
    });

    test('captures error message when repository load fails', () async {
      repo.shouldThrowOnLoad = true;
      await controller.initialize();
      expect(controller.isLoading, isFalse);
      expect(controller.errorMessage, isNotNull);

      controller.clearError();
      expect(controller.errorMessage, isNull);
    });

    test('refresh reloads bags and handles errors gracefully', () async {
      await controller.initialize();
      await repo.insertBag(makeBag(bagCode: 'EXT-1'));
      await controller.refresh();
      expect(controller.allBags.length, 1);

      repo.shouldThrowOnLoad = true;
      await controller.refresh();
      expect(controller.errorMessage, isNotNull);
    });
  });

  group('AppController bag CRUD and reminders', () {
    setUp(() async {
      await controller.initialize();
    });

    test('addBag persists bag and schedules future reminder', () async {
      final created = await controller.addBag(
        makeBag(
          bagCode: 'BAG-001',
          expectedReturnDate: DateTime(2026, 12, 20),
          reminderEnabled: true,
        ),
      );
      expect(created.id, isNotNull);
      expect(controller.allBags.length, 1);
      expect(reminders.scheduledBagIds, [created.id!]);
    });

    test('updateBag modifies bag and reschedules reminder', () async {
      final created = await controller.addBag(makeBag(title: 'Old'));
      final updated = await controller.updateBag(
        created.copyWith(title: 'New Title', cost: 200),
      );
      expect(updated.title, 'New Title');
      expect(controller.bagById(created.id!)?.cost, 200);
      expect(reminders.scheduledBagIds.length, 2);
    });

    test('advanceBagStatus steps queued -> washing -> ready -> collected -> null',
        () async {
      final created = await controller.addBag(makeBag(status: LaundryStatus.queued));
      final w = await controller.advanceBagStatus(created.id!);
      expect(w?.status, LaundryStatus.washing);

      final r = await controller.advanceBagStatus(created.id!);
      expect(r?.status, LaundryStatus.ready);

      final c = await controller.advanceBagStatus(created.id!);
      expect(c?.status, LaundryStatus.collected);
      expect(reminders.canceledBagIds, contains(created.id!));

      final done = await controller.advanceBagStatus(created.id!);
      expect(done, isNull);
    });

    test('deleteBag removes bag, cancels reminder, and restoreBag recovers it',
        () async {
      final created = await controller.addBag(makeBag(bagCode: 'DEL-1'));
      final snapshot = await controller.deleteBag(created.id!);
      expect(snapshot?.bagCode, 'DEL-1');
      expect(controller.allBags, isEmpty);
      expect(reminders.canceledBagIds, contains(created.id!));

      await controller.restoreBag(snapshot!);
      expect(controller.allBags.length, 1);
      expect(controller.bagById(created.id!)?.bagCode, 'DEL-1');
    });

    test('deleteBag returns null for unknown id', () async {
      expect(await controller.deleteBag(999), isNull);
    });

    test('duplicateBag creates a new queued bag with next bag code', () async {
      final src = await controller.addBag(
        makeBag(
          bagCode: 'BAG-001',
          title: 'Cottons',
          status: LaundryStatus.collected,
          items: [makeItem(itemType: 'Shirt', count: 5)],
        ),
      );
      final dup = await controller.duplicateBag(src);
      expect(dup.id, isNot(src.id));
      expect(dup.bagCode, 'BAG-002');
      expect(dup.title, 'Cottons');
      expect(dup.status, LaundryStatus.queued);
      expect(dup.totalItemCount, 5);
    });

    test('clearAllBags removes everything and cancels all reminders', () async {
      await controller.addBag(makeBag(bagCode: 'A'));
      await controller.addBag(makeBag(bagCode: 'B'));
      await controller.clearAllBags();
      expect(controller.allBags, isEmpty);
      expect(reminders.cancelAllCalls, 1);
    });

    test('nextSuggestedBagCode skips existing codes', () async {
      await controller.addBag(makeBag(bagCode: 'BAG-001'));
      await controller.addBag(makeBag(bagCode: 'BAG-002'));
      expect(controller.nextSuggestedBagCode(), 'BAG-003');
    });
  });

  group('AppController filters and sorts', () {
    setUp(() async {
      await controller.initialize();
      await controller.addBag(
        makeBag(
          bagCode: 'B1',
          title: 'Whites',
          status: LaundryStatus.queued,
          cost: 100,
        ),
      );
      await controller.addBag(
        makeBag(
          bagCode: 'B2',
          title: 'Darks',
          status: LaundryStatus.ready,
          cost: 200,
        ),
      );
      await controller.addBag(
        makeBag(
          bagCode: 'B3',
          title: 'Archive',
          status: LaundryStatus.collected,
          collectedDate: DateTime(2026, 12, 10),
          cost: 80,
        ),
      );
    });

    test('active filter controls filteredActiveBags', () {
      expect(controller.filteredActiveBags.length, 2);

      controller.setActiveStatusFilter(BagStatusFilter.ready);
      expect(controller.filteredActiveBags.map((b) => b.bagCode), ['B2']);

      controller.setActiveSearch('whites');
      expect(controller.filteredActiveBags, isEmpty);

      controller.resetActiveFilters();
      expect(controller.filteredActiveBags.length, 2);
      expect(controller.activeSort, BagSortOption.dueSoonest);
    });

    test('activeSort reorders active bags', () {
      controller.setActiveSort(BagSortOption.highestCost);
      expect(controller.filteredActiveBags.map((b) => b.bagCode), ['B2', 'B1']);
    });

    test('history filter controls filteredHistoryBags', () {
      expect(controller.filteredHistoryBags.map((b) => b.bagCode), ['B3']);

      controller.setHistorySearch('nomatch');
      expect(controller.filteredHistoryBags, isEmpty);

      controller.resetHistoryFilters();
      controller.setHistoryDateFilter(BagDateFilter.lastMonth);
      expect(controller.filteredHistoryBags, isEmpty);

      controller.resetHistoryFilters();
      controller.setHistorySort(BagSortOption.lowestCost);
      expect(controller.filteredHistoryBags.length, 1);
    });
  });

  group('AppController settings persistence', () {
    setUp(() async {
      await controller.initialize();
    });

    test('persists onboarding completion and replay', () async {
      expect(controller.settings.onboardingCompleted, isFalse);
      await controller.completeOnboarding();
      expect(controller.settings.onboardingCompleted, isTrue);
      expect((await repo.loadSettings()).onboardingCompleted, isTrue);

      await controller.replayOnboarding();
      expect(controller.settings.onboardingCompleted, isFalse);
    });

    test('persists theme mode, accent, currency, turnaround, vendor', () async {
      await controller.setThemeMode(ThemeMode.dark);
      await controller.setAccentKey('indigo_wash');
      await controller.setCurrencySymbol('\$');
      await controller.setDefaultTurnaroundDays(5);
      await controller.setDefaultVendor('  Hostel Wash  ');

      final reloaded = await repo.loadSettings();
      expect(reloaded.themeMode, ThemeMode.dark);
      expect(reloaded.accentKey, 'indigo_wash');
      expect(reloaded.currencySymbol, '\$');
      expect(reloaded.defaultTurnaroundDays, 5);
      expect(reloaded.defaultVendor, 'Hostel Wash');
    });

    test('clamps invalid turnaround days and unknown accent/currency', () async {
      await controller.setDefaultTurnaroundDays(99);
      await controller.setAccentKey('nonexistent');
      await controller.setCurrencySymbol('ZZZ');
      expect(controller.settings.defaultTurnaroundDays, 30);
      expect(controller.settings.accentKey, 'ocean_teal');
      expect(controller.settings.currencySymbol, '₹');
    });

    test('toggling notifications cancels or reschedules reminders', () async {
      final bag = await controller.addBag(
        makeBag(expectedReturnDate: DateTime(2026, 12, 22)),
      );
      final beforeSched = reminders.scheduledBagIds.length;

      await controller.setNotificationsEnabled(false);
      expect(controller.settings.notificationsEnabled, isFalse);
      expect(reminders.cancelAllCalls, 1);

      await controller.setNotificationsEnabled(true);
      expect(reminders.permissionCalls, 1);
      expect(reminders.scheduledBagIds.length, beforeSched + 1);
      expect(reminders.scheduledBagIds.last, bag.id);
    });

    test('setDefaultReminderTime and sendTestReminder work cleanly', () async {
      await controller.setDefaultReminderTime(
        const TimeOfDay(hour: 19, minute: 30),
      );
      expect(controller.settings.reminderHour, 19);
      expect(controller.settings.reminderMinute, 30);

      await controller.sendTestReminder();
      expect(reminders.testNotificationCalls, 1);
    });
  });
}
