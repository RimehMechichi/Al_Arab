import 'package:intl/intl.dart';

/// Extension methods for DateTime formatting
extension DateTimeFormatting on DateTime {
  /// Format DateTime to a readable string
  String toReadableString() {
    final now = DateTime.now();
    final difference = now.difference(this);

    if (difference.inMinutes < 1) {
      return 'الآن';
    } else if (difference.inMinutes < 60) {
      return 'منذ ${difference.inMinutes} دقيقة';
    } else if (difference.inHours < 24) {
      return 'منذ ${difference.inHours} ساعة';
    } else if (difference.inDays < 7) {
      return 'منذ ${difference.inDays} يوم';
    } else {
      return DateFormat('dd/MM/yyyy').format(this);
    }
  }

  /// Format DateTime to short date string
  String toShortDateString() {
    return DateFormat('dd/MM/yyyy').format(this);
  }

  /// Format DateTime to time string
  String toTimeString() {
    return DateFormat('HH:mm').format(this);
  }
}

/// Extension methods for String formatting
extension StringFormatting on String {
  /// Truncate string to a specific length with ellipsis
  String truncate(int length) {
    if (this.length <= length) {
      return this;
    }
    return '${substring(0, length)}...';
  }

  /// Check if string is empty or whitespace
  bool get isEmptyOrWhitespace {
    return isEmpty || trim().isEmpty;
  }

  /// Capitalize first letter
  String get capitalize {
    if (isEmpty) return this;
    return '${this[0].toUpperCase()}${substring(1)}';
  }
}

/// Extension methods for List formatting
extension ListFormatting<T> on List<T> {
  /// Check if list is empty
  bool get isEmpty => length == 0;

  /// Check if list is not empty
  bool get isNotEmpty => length > 0;

  /// Get item safely from list
  T? getOrNull(int index) {
    if (index >= 0 && index < length) {
      return this[index];
    }
    return null;
  }
}
