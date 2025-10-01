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
      case OrderStatus.completed:
        return "completed";
      case OrderStatus.cancelled:
        return "cancelled";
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
      case OrderStatus.completed:
        return "Completed";
      case OrderStatus.cancelled:
        return "Cancelled";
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
      case OrderStatus.completed:
        return AppColors.primary;
      case OrderStatus.cancelled:
        return Colors.red;
    }
  }

  /// Convert string to enum
  static OrderStatus fromString(String status) {
    return OrderStatus.values.firstWhere(
      (e) => e.stringValue == status.toLowerCase(),
      orElse: () => OrderStatus.pending,
    );
  }
}
