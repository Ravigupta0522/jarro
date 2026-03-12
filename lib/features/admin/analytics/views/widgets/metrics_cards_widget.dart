import 'package:lucide_icons/lucide_icons.dart';
import 'package:vfoods/core/helpers/exports.dart';

class MetricsCardsWidget extends StatelessWidget {
  final double totalRevenue;
  final int totalOrders;
  final double avgOrderValue;
  final double topItemRevenue;
  final String topItemName;
  final String periodText;
  final dynamic comparison;

  const MetricsCardsWidget({
    super.key,
    required this.totalRevenue,
    required this.totalOrders,
    required this.avgOrderValue,
    required this.topItemRevenue,
    required this.topItemName,
    required this.periodText,
    this.comparison,
  });

  @override
  Widget build(BuildContext context) {
    final revenueChange = comparison?.revenueChange ?? 0.0;
    final ordersChange = comparison?.ordersChange ?? 0.0;

    return Wrap(
      spacing: 12,
      runSpacing: 12,
      children: [
        _buildCompactMetricCard(
          title: AppStrings.revenue.tr,
          value: '${AppStrings.rupee.tr}${_formatNumber(totalRevenue)}',
          subtitle: periodText,
          change: revenueChange,
          icon: LucideIcons.indianRupee,
          gradientColors: [const Color(0xFF667EEA), const Color(0xFF764BA2)],
        ),
        _buildCompactMetricCard(
          title: AppStrings.orders.tr,
          value: totalOrders.toString(),
          subtitle: periodText,
          change: ordersChange,
          icon: LucideIcons.shoppingBag,
          gradientColors: [const Color(0xFF11998E), const Color(0xFF38EF7D)],
        ),
        _buildCompactMetricCard(
          title: AppStrings.avgValue.tr,
          value: '${AppStrings.rupee.tr}${avgOrderValue.toStringAsFixed(0)}',
          subtitle: periodText,
          change: 0.0,
          icon: LucideIcons.trendingUp,
          gradientColors: [const Color(0xFFFF6B6B), const Color(0xFFFFE66D)],
        ),
        _buildCompactMetricCard(
          title: AppStrings.topItem.tr,
          value: '${AppStrings.rupee.tr}${_formatNumber(topItemRevenue)}',
          subtitle: topItemName.length > 15
              ? '${topItemName.substring(0, 15)}${AppStrings.ellipsis.tr}'
              : topItemName,
          change: 0.0,
          icon: LucideIcons.award,
          gradientColors: [const Color(0xFFFF9A56), const Color(0xFFFF6A88)],
        ),
      ],
    );
  }

  Widget _buildCompactMetricCard({
    required String title,
    required String value,
    required double change,
    required IconData icon,
    required List<Color> gradientColors,
    String? subtitle,
  }) {
    final isPositive = change >= 0;
    final hasChange = change != 0.0;

    return Container(
      width: Helpers.isDesktop ? 260 : (Get.width - 44) / 2,
      height: 125,
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: gradientColors,
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(12),
        boxShadow: [
          BoxShadow(
            color: gradientColors[0].withOpacity(0.25),
            blurRadius: 8,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Stack(
        children: [
          Positioned(
            right: -15,
            top: -15,
            child: Icon(
              icon,
              size: 90,
              color: Colors.white.withOpacity(0.15),
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(14),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Icon(icon, color: Colors.white, size: 20),
                    if (hasChange)
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 6,
                          vertical: 2,
                        ),
                        decoration: BoxDecoration(
                          color: Colors.white.withOpacity(0.25),
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Row(
                          children: [
                            Icon(
                              isPositive
                                  ? LucideIcons.arrowUp
                                  : LucideIcons.arrowDown,
                              size: 10,
                              color: Colors.white,
                            ),
                            const SizedBox(width: 2),
                            Text(
                              '${change.abs().toStringAsFixed(1)}${AppStrings.percentSymbol.tr}',
                              style: f11SemiboldWhite,
                            ),
                          ],
                        ),
                      ),
                  ],
                ),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      value,
                      style: f22BoldWhite,
                    ),
                    const SizedBox(height: 2),
                    Text(
                      title,
                      style: f12SemiboldWhite,
                    ),
                    if (subtitle != null) ...[
                      const SizedBox(height: 2),
                      Text(
                        subtitle,
                        style: f10RegularWhite,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ],
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  String _formatNumber(double number) {
    if (number >= 10000000) {
      return '${(number / 10000000).toStringAsFixed(1)}${AppStrings.cr.tr}';
    } else if (number >= 100000) {
      return '${(number / 100000).toStringAsFixed(1)}${AppStrings.lakh.tr}';
    } else if (number >= 1000) {
      return '${(number / 1000).toStringAsFixed(1)}${AppStrings.thousand.tr}';
    }
    return number.toStringAsFixed(0);
  }
}
