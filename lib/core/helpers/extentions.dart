import 'package:intl/intl.dart';
import 'package:vfoods/core/helpers/exports.dart';

extension StringExtensions on String? {
  bool get isNullEmptyOrWhitespace =>
      this == null || this!.isEmpty || this!.trim().isEmpty;

  bool get isNotNullEmptyOrWhitespace => !isNullEmptyOrWhitespace;
}

extension CurrencyExtension on num? {
  String toINRCurrency({String fallback = '₹0'}) {
    if (this == null) return fallback;
    final isWhole = this! % 1 == 0;

    return NumberFormat.currency(
      locale: 'en_IN',
      symbol: '₹',
      decimalDigits: isWhole ? 0 : 2,
    ).format(this!);
  }
}

extension OrderStatusX on OrderStatus {
  /// Convert enum to string (for API or display)
  String get stringValue {
    switch (this) {
      case OrderStatus.pending:
        return "pending";
      case OrderStatus.preparing:
        return "preparing";
      case OrderStatus.ready:
        return "ready";
      case OrderStatus.delivered:
        return "delivered";
      case OrderStatus.cancelled:
        return "cancelled";
      case OrderStatus.completed:
        return "completed";
    }
  }

  /// Readable label for UI
  String get label {
    switch (this) {
      case OrderStatus.pending:
        return "Pending";
      case OrderStatus.preparing:
        return "Preparing";
      case OrderStatus.ready:
        return "Ready";
      case OrderStatus.delivered:
        return "Delivered";
      case OrderStatus.cancelled:
        return "Cancelled";
      case OrderStatus.completed:
        return "Completed";
    }
  }

  /// Color for UI (optional)
  Color get color {
    switch (this) {
      case OrderStatus.pending:
        return Colors.orange;
      case OrderStatus.preparing:
        return Colors.yellow.shade700;
      case OrderStatus.ready:
        return Colors.blue;
      case OrderStatus.delivered:
        return Colors.green;
      case OrderStatus.cancelled:
        return Colors.red;
      case OrderStatus.completed:
        return Colors.green.shade700;
    }
  }

  /// Convert string to enum
  static OrderStatus fromString(String status) {
    final normalized = status.toLowerCase().trim();

    // Handle 'complete' as 'completed'
    if (normalized == 'complete') {
      return OrderStatus.completed;
    }

    return OrderStatus.values.firstWhere(
      (e) => e.stringValue == normalized,
      orElse: () => OrderStatus.pending,
    );
  }
}
