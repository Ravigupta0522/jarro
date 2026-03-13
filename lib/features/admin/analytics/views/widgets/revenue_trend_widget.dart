import 'package:lucide_icons/lucide_icons.dart';
import 'package:vfoods/core/helpers/exports.dart';

class RevenueTrendWidget extends StatelessWidget {
  final List<dynamic> timeSeries;
  final List<dynamic> paymentMethods;
  final String Function(double) formatNumber;

  const RevenueTrendWidget({
    super.key,
    required this.timeSeries,
    required this.paymentMethods,
    required this.formatNumber,
  });

  @override
  Widget build(BuildContext context) {
    // Take last 14 days for better visualization
    final displayData = timeSeries.length > 14
        ? timeSeries.sublist(timeSeries.length - 14)
        : timeSeries;

    final maxRevenue = displayData.fold<double>(
      0,
      (max, item) => (item.totalRevenue ?? 0) > max
          ? (item.totalRevenue ?? 0).toDouble()
          : max,
    );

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
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Row(
                children: [
                  const Icon(LucideIcons.trendingUp,
                      size: 16, color: AppColors.primary),
                  const SizedBox(width: 8),
                  Text(
                    AppStrings.revenueTrend.tr,
                    style: f14BoldBlack,
                  ),
                ],
              ),
              if (paymentMethods.isNotEmpty)
                Row(
                  children: paymentMethods.map<Widget>((method) {
                    return Padding(
                      padding: const EdgeInsets.only(left: 12),
                      child: Row(
                        children: [
                          Container(
                            width: 8,
                            height: 8,
                            decoration: BoxDecoration(
                              color: _getPaymentMethodColor(method.id ?? ''),
                              shape: BoxShape.circle,
                            ),
                          ),
                          const SizedBox(width: 4),
                          Text(
                            _formatPaymentMethod(method.id ?? ''),
                            style: f10SemiboldGrey,
                          ),
                        ],
                      ),
                    );
                  }).toList(),
                ),
            ],
          ),
          const SizedBox(height: 14),
          // Simple Bar Chart
          SizedBox(
            height: 180,
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.end,
              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
              children: displayData.map<Widget>((item) {
                final revenue = (item.totalRevenue ?? 0).toDouble();
                final height =
                    maxRevenue > 0 ? (revenue / maxRevenue) * 140 : 0.0;
                final date = item.date;
                final day = date?.day ?? 0;

                return Expanded(
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 2),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.end,
                      children: [
                        // Only show revenue text if bar is tall enough
                        if (revenue > 0 && height > 40)
                          Text(
                            '${AppStrings.rupee.tr}${formatNumber(revenue)}',
                            style: f10SemiboldGrey,
                            maxLines: 1,
                            overflow: TextOverflow.clip,
                          ),
                        if (revenue > 0 && height > 40)
                          const SizedBox(height: 4),
                        Container(
                          width: double.infinity,
                          height: height.clamp(5.0, 140.0),
                          decoration: BoxDecoration(
                            gradient: LinearGradient(
                              colors: [
                                AppColors.primary,
                                AppColors.primary.withOpacity(0.6),
                              ],
                              begin: Alignment.topCenter,
                              end: Alignment.bottomCenter,
                            ),
                            borderRadius: const BorderRadius.vertical(
                              top: Radius.circular(4),
                            ),
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          '$day',
                          style: f10SemiboldGrey,
                        ),
                      ],
                    ),
                  ),
                );
              }).toList(),
            ),
          ),
          const SizedBox(height: 8),
          // Payment Methods Summary
          if (paymentMethods.isNotEmpty) ...[
            const Divider(height: 20),
            Wrap(
              spacing: 16,
              runSpacing: 8,
              children: paymentMethods.map<Widget>((method) {
                return Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 8,
                        vertical: 4,
                      ),
                      decoration: BoxDecoration(
                        color: _getPaymentMethodColor(method.id ?? '')
                            .withOpacity(0.1),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Row(
                        children: [
                          Text(
                            _formatPaymentMethod(method.id ?? ''),
                            style: f11SemiboldPrimary.copyWith(
                              color: _getPaymentMethodColor(method.id ?? ''),
                            ),
                          ),
                          const SizedBox(width: 6),
                          Text(
                            '${AppStrings.rupee.tr}${formatNumber((method.totalRevenue ?? 0).toDouble())}',
                            style: f11BoldBlack.copyWith(
                              color: _getPaymentMethodColor(method.id ?? ''),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                );
              }).toList(),
            ),
          ],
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
