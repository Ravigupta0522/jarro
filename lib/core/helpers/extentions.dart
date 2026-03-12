import 'package:intl/intl.dart';
import 'package:vfoods/core/helpers/exports.dart';

extension StringExtensions on String? {
  bool get isNullEmptyOrWhitespace =>
      this == null || this!.isEmpty || this!.trim().isEmpty;

  bool get isNotNullEmptyOrWhitespace => !isNullEmptyOrWhitespace;

  String get toTitleCase {
    if (isNullEmptyOrWhitespace) return "";
    return this!.split(' ').map((word) {
      if (word.isEmpty) return word;
      if (word.length == 1) return word.toUpperCase();
      return word[0].toUpperCase() + word.substring(1).toLowerCase();
    }).join(' ');
  }
}

extension CurrencyExtension on num? {
  String toINRCurrency({String fallback = '₹0'}) {
    if (this == null) return fallback;
    final isWhole = this! % 1 == 0;

    return NumberFormat.currency(
      locale: 'en_IN',
      symbol: AppStrings.rupeeSymbol.tr,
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
        return AppStrings.statusPending.tr;
      case OrderStatus.preparing:
        return AppStrings.statusPreparing.tr;
      case OrderStatus.ready:
        return AppStrings.statusReady.tr;
      case OrderStatus.delivered:
        return AppStrings.statusDelivered.tr;
      case OrderStatus.cancelled:
        return AppStrings.statusCancelled.tr;
      case OrderStatus.completed:
        return AppStrings.statusCompleted.tr;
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
        return AppColors.primary;
      case OrderStatus.cancelled:
        return Colors.red;
      case OrderStatus.completed:
        return AppColors.green;
    }
  }

  static Color statusColor(String status) {
    switch (status.toLowerCase()) {
      case 'paid':
        return Colors.green;
      case 'pending':
        return Colors.orange;
      case 'cancelled':
        return Colors.red;
      case 'completed':
        return AppColors.primary;
      case 'delivered':
        return Colors.green;
      case 'preparing':
        return Colors.yellow.shade700;
      case 'ready':
        return Colors.blue;
      default:
        return Colors.grey;
    }
  }

  static Color tableStatusColor(String status) {
    switch (status.toLowerCase()) {
      case 'available':
        return AppColors.green;
      case 'occupied':
        return AppColors.red;
      case 'reserved':
        return AppColors.blue;
      default:
        return AppColors.grey;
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

extension PaymentStatusExtension on PaymentStatus {
  String get value {
    switch (this) {
      case PaymentStatus.pending:
        return 'pending_verification';
      case PaymentStatus.verified:
        return 'verified';
      case PaymentStatus.rejected:
        return 'rejected';
    }
  }

  String get label {
    switch (this) {
      case PaymentStatus.pending:
        return AppStrings.pendingVerification.tr;
      case PaymentStatus.verified:
        return AppStrings.verified.tr;
      case PaymentStatus.rejected:
        return AppStrings.rejected.tr;
    }
  }
}
