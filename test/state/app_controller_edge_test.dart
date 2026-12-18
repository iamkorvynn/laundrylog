import 'package:flutter_test/flutter_test.dart';
import 'package:laundrylog/core/bag_filter.dart';
import 'package:laundrylog/models/app_settings.dart';
import 'package:laundrylog/models/laundry_status.dart';
import 'package:laundrylog/state/app_controller.dart';
import 'package:material_ui/material_ui.dart';

import '../helpers/test_fakes.dart';

void main() {
  late InMemoryLaundryRepository repo;
  late RecordingReminderService reminders;
  late AppController controller;

  setUp(() async {
    repo = InMemoryLaundryRepository();
    reminders = RecordingReminderService();
    controller = AppController(
      repository: repo,
      reminders: reminders,
      clock: () => kTestNow,
    );
    await controller.initialize();
  });

  group('AppController advanced behavior', () {
    test('bagById returns null when missing', () {
      expect(controller.bagById(404), isNull);
    });

    test('setBagStatus jumps directly from queued to ready', () async {
      final bag = await controller.addBag(makeBag(status: LaundryStatus.queued));
      final updated = await controller.setBagStatus(bag.id!, LaundryStatus.ready);
      expect(updated.status, LaundryStatus.ready);
      expect(updated.history.last.fromStatus, LaundryStatus.queued);
      expect(updated.history.last.toStatus, LaundryStatus.ready);
    });

    test('setBagStatus to collected cancels reminder and updates stats',
        () async {
      final bag = await controller.addBag(makeBag(status: LaundryStatus.ready));
      await controller.setBagStatus(bag.id!, LaundryStatus.collected);
      expect(reminders.canceledBagIds, contains(bag.id!));
      expect(controller.stats.collectedCount, 1);
      expect(controller.stats.activeBags, 0);
    });

    test('setNotificationsEnabled true requests permission and saves pref',
        () async {
      reminders.grantPermission = false;
      await controller.setNotificationsEnabled(false);
      await controller.setNotificationsEnabled(true);
      expect(reminders.permissionCalls, 1);
      expect(controller.settings.notificationsEnabled, isTrue);
    });

    test('setDefaultReminderTime persists reminderHour and reminderMinute',
        () async {
      await controller.setDefaultReminderTime(
        const TimeOfDay(hour: 18, minute: 15),
      );
      expect(controller.settings.reminderHour, 18);
      expect(controller.settings.reminderMinute, 15);
      final persisted = await repo.loadSettings();
      expect(persisted.reminderHour, 18);
      expect(persisted.reminderMinute, 15);
    });

    test('updateBag error propagates while leaving error state or rethrowing',
        () async {
      final bag = await controller.addBag(makeBag());
      repo.shouldThrowOnSave = true;
      await expectLater(
        controller.updateBag(bag.copyWith(title: 'Fail')),
        throwsStateError,
      );
    });

    test('addBag error propagates cleanly', () async {
      repo.shouldThrowOnSave = true;
      await expectLater(
        controller.addBag(makeBag()),
        throwsStateError,
      );
      expect(controller.allBags, isEmpty);
    });

    test('nextSuggestedBagCode fills lowest free slot after existing prefix',
        () async {
      await controller.addBag(makeBag(bagCode: 'BAG-001'));
      await controller.addBag(makeBag(bagCode: 'BAG-003'));
      expect(controller.nextSuggestedBagCode(), 'BAG-004');
    });

    test('resetHistoryFilters restores defaults', () {
      controller.setHistorySearch('kurta');
      controller.setHistoryDateFilter(BagDateFilter.lastMonth);
      controller.setHistorySort(BagSortOption.highestCost);
      controller.resetHistoryFilters();
      expect(controller.historySearchQuery, isEmpty);
      expect(controller.historyDateFilter, BagDateFilter.allTime);
      expect(controller.historySort, BagSortOption.newestDropOff);
    });

    test('all AccentPalette keys are accepted by setAccentKey', () async {
      for (final palette in AccentPalette.all) {
        await controller.setAccentKey(palette.key);
        expect(controller.settings.accentKey, palette.key);
      }
    });

    test('all CurrencyOption symbols are accepted by setCurrencySymbol',
        () async {
      for (final currency in CurrencyOption.all) {
        await controller.setCurrencySymbol(currency.symbol);
        expect(controller.settings.currencySymbol, currency.symbol);
      }
    });

    test('setDefaultTurnaroundDays clamps low values to 1', () async {
      await controller.setDefaultTurnaroundDays(0);
      expect(controller.settings.defaultTurnaroundDays, 1);
      await controller.setDefaultTurnaroundDays(-5);
      expect(controller.settings.defaultTurnaroundDays, 1);
    });

    test('stats recompute automatically after add, advance, and delete',
        () async {
      expect(controller.stats.isEmpty, isTrue);
      final bag = await controller.addBag(makeBag(cost: 220));
      expect(controller.stats.totalSpend, 220);
      expect(controller.stats.queuedCount, 1);

      await controller.advanceBagStatus(bag.id!);
      expect(controller.stats.queuedCount, 0);
      expect(controller.stats.washingCount, 1);

      await controller.deleteBag(bag.id!);
      expect(controller.stats.isEmpty, isTrue);
    });
  });
}
