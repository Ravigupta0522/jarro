import 'package:lucide_icons/lucide_icons.dart';
import 'package:vfoods/core/helpers/exports.dart';

class PaymentStatsWidget extends StatelessWidget {
  final List<dynamic> paymentMethods;
  final dynamic metrics;
  final String Function(double) formatNumber;

  const PaymentStatsWidget({
    super.key,
    required this.paymentMethods,
    this.metrics,
    required this.formatNumber,
  });

  @override
  Widget build(BuildContext context) {
    final completionRate = metrics?.paymentCompletionRate ?? 0.0;
    final pendingCount = metrics?.pendingPayments?.count ?? 0;
    final pendingAmount =
        (metrics?.pendingPayments?.totalAmount ?? 0).toDouble();

    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.04),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(LucideIcons.creditCard,
                  size: 16, color: AppColors.primary),
              const SizedBox(width: 8),
              Text(
                AppStrings.paymentStatistics.tr,
                style: f14BoldBlack,
              ),
            ],
          ),
          const SizedBox(height: 12),
          // Completion Rate
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: completionRate > 50
                  ? const Color(0xFF10B981).withOpacity(0.1)
                  : const Color(0xFFF59E0B).withOpacity(0.1),
              borderRadius: BorderRadius.circular(8),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      AppStrings.completionRate.tr,
                      style: f10SemiboldGrey,
                    ),
                    const SizedBox(height: 4),
                    Text(
                      '${completionRate.toStringAsFixed(1)}${AppStrings.percentSymbol.tr}',
                      style: f18BoldGreen.copyWith(
                        color: completionRate > 50
                            ? const Color(0xFF10B981)
                            : const Color(0xFFF59E0B),
                      ),
                    ),
                  ],
                ),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    Text(
                      '${AppStrings.pending.tr}${AppStrings.colon.tr} $pendingCount',
                      style: f10SemiboldGrey,
                    ),
                    Text(
                      '${AppStrings.rupee.tr}${formatNumber(pendingAmount)}',
                      style: f12BoldOrange,
                    ),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(height: 12),
          // Payment Methods
          ...paymentMethods.map((method) {
            final methodName = method.method ?? AppStrings.unknown.tr;
            final count = method.count ?? 0;
            final amount = (method.totalAmount ?? 0).toDouble();
            final avgValue = (method.avgTransactionValue ?? 0).toDouble();

            return Padding(
              padding: const EdgeInsets.only(bottom: 10),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Row(
                        children: [
                          Container(
                            width: 8,
                            height: 8,
                            decoration: BoxDecoration(
                              color: _getPaymentMethodColor(methodName),
                              shape: BoxShape.circle,
                            ),
                          ),
                          const SizedBox(width: 8),
                          Text(
                            _formatPaymentMethod(methodName),
                            style: f12BoldBlack,
                          ),
                          const SizedBox(width: 8),
                          Text(
                            '($count)',
                            style: f10SemiboldGrey,
                          ),
                        ],
                      ),
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.end,
                        children: [
                          Text(
                            '${AppStrings.rupee.tr}${formatNumber(amount)}',
                            style: f12BoldPrimary,
                          ),
                          Text(
                            '${AppStrings.avg.tr}${AppStrings.colon.tr} ${AppStrings.rupee.tr}${formatNumber(avgValue)}',
                            style: f10SemiboldGrey,
                          ),
                        ],
                      ),
                    ],
                  ),
                ],
              ),
            );
          }),
        ],
      ),
    );
  }

  String _formatPaymentMethod(String method) {
    switch (method.toLowerCase()) {
      case 'cash':
        return AppStrings.cash.tr;
      case 'upi':
        return AppStrings.upi.tr;
      case 'card':
        return AppStrings.card.tr;
      case 'online':
        return AppStrings.online.tr;
      default:
        return method.toUpperCase();
    }
  }

  Color _getPaymentMethodColor(String method) {
    switch (method.toLowerCase()) {
      case 'cash':
        return const Color(0xFF10B981);
      case 'upi':
        return const Color(0xFF3B82F6);
      case 'card':
        return const Color(0xFFF59E0B);
      case 'online':
        return const Color(0xFF8B5CF6);
      default:
        return Colors.grey;
    }
  }
}
