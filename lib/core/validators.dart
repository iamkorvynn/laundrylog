/// Pure form validation rules for bags, items, and settings.
abstract final class LaundryValidators {
  static const int maxTitleLength = 60;
  static const int maxCodeLength = 24;
  static const int maxVendorLength = 50;
  static const int maxNotesLength = 300;
  static const int maxItemTypeLength = 40;
  static const int maxColorLength = 24;
  static const int minItemCount = 1;
  static const int maxItemCount = 200;
  static const double maxCost = 100000.0;
  static const int minTurnaroundDays = 1;
  static const int maxTurnaroundDays = 30;

  static String? validateTitle(String? value) {
    final trimmed = value?.trim() ?? '';
    if (trimmed.isEmpty) return 'Enter a bag label';
    if (trimmed.length < 2) return 'Label must be at least 2 characters';
    if (trimmed.length > maxTitleLength) {
      return 'Label cannot exceed $maxTitleLength characters';
    }
    return null;
  }

  static String? validateBagCode(String? value) {
    final trimmed = value?.trim() ?? '';
    if (trimmed.isEmpty) return 'Enter a bag tag or code';
    if (trimmed.length > maxCodeLength) {
      return 'Tag cannot exceed $maxCodeLength characters';
    }
    final allowed = RegExp(r'^[A-Za-z0-9\-_#/\s]+$');
    if (!allowed.hasMatch(trimmed)) {
      return 'Use letters, numbers, -, _, #, or / only';
    }
    return null;
  }

  static String? validateVendor(String? value) {
    final trimmed = value?.trim() ?? '';
    if (trimmed.length > maxVendorLength) {
      return 'Name cannot exceed $maxVendorLength characters';
    }
    return null;
  }

  static String? validateCost(String? value) {
    final trimmed = value?.trim() ?? '';
    if (trimmed.isEmpty) return null; // Optional; defaults to 0
    final normalized = trimmed.replaceAll(',', '');
    final parsed = double.tryParse(normalized);
    if (parsed == null || !parsed.isFinite) {
      return 'Enter a valid amount';
    }
    if (parsed < 0) return 'Cost cannot be negative';
    if (parsed > maxCost) return 'Cost cannot exceed $maxCost';
    return null;
  }

  /// Parses an optional cost string safely into a non-negative double.
  static double parseCost(String? value) {
    final trimmed = value?.trim().replaceAll(',', '') ?? '';
    if (trimmed.isEmpty) return 0.0;
    final parsed = double.tryParse(trimmed);
    if (parsed == null || !parsed.isFinite || parsed < 0) return 0.0;
    return parsed > maxCost ? maxCost : parsed;
  }

  static String? validateDateOrder(DateTime dropOff, DateTime expectedReturn) {
    final drop = DateTime(dropOff.year, dropOff.month, dropOff.day);
    final due = DateTime(
      expectedReturn.year,
      expectedReturn.month,
      expectedReturn.day,
    );
    if (due.isBefore(drop)) {
      return 'Return date cannot be before drop-off date';
    }
    return null;
  }

  static String? validateNotes(String? value) {
    final trimmed = value?.trim() ?? '';
    if (trimmed.length > maxNotesLength) {
      return 'Notes cannot exceed $maxNotesLength characters';
    }
    return null;
  }

  static String? validateItemType(String? value) {
    final trimmed = value?.trim() ?? '';
    if (trimmed.isEmpty) return 'Choose or enter an item type';
    if (trimmed.length > maxItemTypeLength) {
      return 'Type cannot exceed $maxItemTypeLength characters';
    }
    return null;
  }

  static String? validateItemColor(String? value) {
    final trimmed = value?.trim() ?? '';
    if (trimmed.isEmpty) return 'Pick or enter a colour';
    if (trimmed.length > maxColorLength) {
      return 'Colour cannot exceed $maxColorLength characters';
    }
    return null;
  }

  static String? validateItemCount(int count) {
    if (count < minItemCount) return 'Count must be at least $minItemCount';
    if (count > maxItemCount) return 'Count cannot exceed $maxItemCount';
    return null;
  }

  static String? validateTurnaroundDays(int days) {
    if (days < minTurnaroundDays) {
      return 'Turnaround must be at least $minTurnaroundDays day';
    }
    if (days > maxTurnaroundDays) {
      return 'Turnaround cannot exceed $maxTurnaroundDays days';
    }
    return null;
  }
}
