import 'package:flutter/widgets.dart';
import '../core/phosphor_icons.dart';

/// Lifecycle pipeline for a hostel laundry bag.
enum LaundryStatus {
  queued,
  washing,
  ready,
  collected;

  /// Human-readable label shown in chips, cards, and timelines.
  String get label {
    switch (this) {
      case LaundryStatus.queued:
        return 'Queued';
      case LaundryStatus.washing:
        return 'Washing';
      case LaundryStatus.ready:
        return 'Ready';
      case LaundryStatus.collected:
        return 'Collected';
    }
  }

  /// Short subtitle describing what the stage means.
  String get description {
    switch (this) {
      case LaundryStatus.queued:
        return 'Dropped off and waiting in queue';
      case LaundryStatus.washing:
        return 'Currently being washed & dried';
      case LaundryStatus.ready:
        return 'Clean and ready for pickup';
      case LaundryStatus.collected:
        return 'Picked up and archived';
    }
  }

  /// Value stored in SQLite.
  String get storageKey => name;

  /// Pipeline index (0..3).
  int get stepIndex => index;

  /// Fractional progress along the pipeline (0.25..1.0).
  double get progress => (index + 1) / LaundryStatus.values.length;

  /// Whether the bag is still active (not yet collected).
  bool get isActive => this != LaundryStatus.collected;

  /// Next status in the pipeline, or `null` if already collected.
  LaundryStatus? get next {
    if (index + 1 < LaundryStatus.values.length) {
      return LaundryStatus.values[index + 1];
    }
    return null;
  }

  /// Previous status in the pipeline, or `null` if queued.
  LaundryStatus? get previous {
    if (index > 0) {
      return LaundryStatus.values[index - 1];
    }
    return null;
  }

  /// Label for the primary action that advances to the next stage.
  String get nextActionLabel {
    switch (this) {
      case LaundryStatus.queued:
        return 'Start Washing';
      case LaundryStatus.washing:
        return 'Mark Ready';
      case LaundryStatus.ready:
        return 'Mark Collected';
      case LaundryStatus.collected:
        return 'Collected';
    }
  }

  /// Regular Phosphor icon representing this status.
  IconData get icon {
    switch (this) {
      case LaundryStatus.queued:
        return PhosphorIconsRegular.hourglassMedium;
      case LaundryStatus.washing:
        return PhosphorIconsRegular.washingMachine;
      case LaundryStatus.ready:
        return PhosphorIconsRegular.checkCircle;
      case LaundryStatus.collected:
        return PhosphorIconsRegular.archive;
    }
  }

  /// Filled Phosphor icon representing an active/completed status.
  IconData get filledIcon {
    switch (this) {
      case LaundryStatus.queued:
        return PhosphorIconsFill.hourglassMedium;
      case LaundryStatus.washing:
        return PhosphorIconsFill.washingMachine;
      case LaundryStatus.ready:
        return PhosphorIconsFill.checkCircle;
      case LaundryStatus.collected:
        return PhosphorIconsFill.archive;
    }
  }

  /// Parses a persisted string value, defaulting to [queued] if unknown.
  static LaundryStatus fromStorageKey(String? raw) {
    if (raw == null) return LaundryStatus.queued;
    final normalized = raw.trim().toLowerCase();
    for (final status in LaundryStatus.values) {
      if (status.name == normalized) return status;
    }
    return LaundryStatus.queued;
  }
}
