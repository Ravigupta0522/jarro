import 'package:intl/intl.dart';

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
