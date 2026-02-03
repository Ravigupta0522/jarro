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
          const Row(
            children: [
              Icon(LucideIcons.creditCard, size: 16, color: AppColors.primary),
              SizedBox(width: 8),
              Text(
                AppStrings.paymentStatistics,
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
                    const Text(
                      AppStrings.completionRate,
                      style: f10SemiboldGrey,
                    ),
                    const SizedBox(height: 4),
                    Text(
                      '${completionRate.toStringAsFixed(1)}${AppStrings.percentSymbol}',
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
                      '${AppStrings.pending}${AppStrings.colon} $pendingCount',
                      style: f10SemiboldGrey,
                    ),
                    Text(
                      '${AppStrings.rupee}${formatNumber(pendingAmount)}',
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
            final methodName = method.method ?? AppStrings.unknown;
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
                            '${AppStrings.rupee}${formatNumber(amount)}',
                            style: f12BoldPrimary,
                          ),
                          Text(
                            '${AppStrings.avg}${AppStrings.colon} ${AppStrings.rupee}${formatNumber(avgValue)}',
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
        return AppStrings.cash;
      case 'upi':
        return AppStrings.upi;
      case 'card':
        return AppStrings.card;
      case 'online':
        return AppStrings.online;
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
