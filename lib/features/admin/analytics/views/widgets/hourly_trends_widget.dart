import 'package:lucide_icons/lucide_icons.dart';
import 'package:vfoods/core/helpers/exports.dart';

class HourlyTrendsWidget extends StatelessWidget {
  final List<dynamic> hourlyPattern;
  final List<dynamic> dayOfWeek;
  final dynamic insights;
  final String Function(double) formatNumber;

  const HourlyTrendsWidget({
    super.key,
    required this.hourlyPattern,
    required this.dayOfWeek,
    this.insights,
    required this.formatNumber,
  });

  @override
  Widget build(BuildContext context) {
    final isDesktop = MediaQuery.of(context).size.width > 768;
    final peakHour = insights?.peakHour?.hour ?? 0;
    final peakOrders = insights?.peakHour?.orderCount ?? 0;

    return Column(
      children: [
        // Peak Hour Insight Card
        if (peakHour > 0)
          Container(
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              gradient: const LinearGradient(
                colors: [Color(0xFF667EEA), Color(0xFF764BA2)],
              ),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Row(
              children: [
                const Icon(LucideIcons.zap, color: Colors.white, size: 20),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        AppStrings.peakHour.tr,
                        style: f11SemiboldWhite,
                      ),
                      Text(
                        '${_formatHour(peakHour)} ${AppStrings.hyphen.tr} $peakOrders ${AppStrings.ordersLower.tr}',
                        style: f16BoldWhite,
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        if (peakHour > 0) const SizedBox(height: 16),

        // Charts - Responsive Layout
        isDesktop
            ? Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(
                    child: _buildHourlyPatternChart(hourlyPattern, peakHour),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: _buildDayOfWeekChart(dayOfWeek),
                  ),
                ],
              )
            : Column(
                children: [
                  _buildHourlyPatternChart(hourlyPattern, peakHour),
                  const SizedBox(height: 16),
                  _buildDayOfWeekChart(dayOfWeek),
                ],
              ),
      ],
    );
  }

  // 24-Hour Pattern Chart
  Widget _buildHourlyPatternChart(List<dynamic> hourlyData, int peakHour) {
    final maxOrders = hourlyData.fold<int>(
      0,
      (max, item) =>
          (item.orderCount ?? 0) > max ? (item.orderCount ?? 0) : max,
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
            children: [
              const Icon(LucideIcons.clock, size: 16, color: AppColors.primary),
              const SizedBox(width: 8),
              Text(
                AppStrings.hourlyPattern.tr,
                style: f14BoldBlack,
              ),
            ],
          ),
          const SizedBox(height: 14),
          SizedBox(
            height: 130,
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.end,
              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
              children: hourlyData.map<Widget>((item) {
                final hour = item.hour ?? 0;
                final orders = item.orderCount ?? 0;
                final isPeak = hour == peakHour;
                final height = maxOrders > 0 ? (orders / maxOrders) * 100 : 0.0;

                return Expanded(
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 1),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.end,
                      children: [
                        if (orders > 0 && height > 25)
                          Text(
                            '$orders',
                            style: f9SemiboldGrey.copyWith(
                              color: isPeak
                                  ? AppColors.primary
                                  : Colors.grey.shade600,
                              fontWeight:
                                  isPeak ? FontWeight.bold : FontWeight.w600,
                            ),
                          ),
                        if (orders > 0 && height > 25)
                          const SizedBox(height: 2),
                        Container(
                          width: double.infinity,
                          height: height.clamp(3.0, 100.0),
                          decoration: BoxDecoration(
                            color: isPeak
                                ? AppColors.primary
                                : AppColors.primary.withOpacity(0.4),
                            borderRadius: const BorderRadius.vertical(
                              top: Radius.circular(2),
                            ),
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          '$hour${AppStrings.hourSuffix.tr}',
                          style: f9SemiboldGrey.copyWith(
                            color: isPeak
                                ? AppColors.primary
                                : Colors.grey.shade600,
                            fontWeight:
                                isPeak ? FontWeight.bold : FontWeight.w400,
                          ),
                        ),
                      ],
                    ),
                  ),
                );
              }).toList(),
            ),
          ),
        ],
      ),
    );
  }

  // Day of Week Chart
  Widget _buildDayOfWeekChart(List<dynamic> dayData) {
    final maxOrders = dayData.fold<int>(
      0,
      (max, item) =>
          (item.orderCount ?? 0) > max ? (item.orderCount ?? 0) : max,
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
            children: [
              const Icon(LucideIcons.calendar,
                  size: 16, color: AppColors.primary),
              const SizedBox(width: 8),
              Text(
                AppStrings.dayOfWeek.tr,
                style: f14BoldBlack,
              ),
            ],
          ),
          const SizedBox(height: 14),
          SizedBox(
            height: 120,
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.end,
              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
              children: dayData.map<Widget>((item) {
                final dayName = item.dayName ?? '';
                final orders = item.orderCount ?? 0;
                final revenue = (item.totalRevenue ?? 0).toDouble();
                final height = maxOrders > 0 ? (orders / maxOrders) * 80 : 0.0;
                final shortName = dayName.length >= 3 ? dayName.substring(0, 3) : dayName;

                return Expanded(
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 3),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.end,
                      children: [
                        if (orders > 0)
                          Column(
                            children: [
                              Text(
                                '$orders',
                                style: f9SemiboldGrey,
                              ),
                              Text(
                                '${AppStrings.rupee.tr}${formatNumber(revenue)}',
                                style: f9SemiboldGrey,
                              ),
                            ],
                          ),
                        const SizedBox(height: 2),
                        Container(
                          width: double.infinity,
                          height: height.clamp(5.0, 80.0),
                          decoration: BoxDecoration(
                            gradient: LinearGradient(
                              colors: [
                                const Color(0xFF11998E),
                                const Color(0xFF11998E).withOpacity(0.6),
                              ],
                              begin: Alignment.topCenter,
                              end: Alignment.bottomCenter,
                            ),
                            borderRadius: const BorderRadius.vertical(
                              top: Radius.circular(3),
                            ),
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          shortName,
                          style: f10SemiboldGrey,
                        ),
                      ],
                    ),
                  ),
                );
              }).toList(),
            ),
          ),
        ],
      ),
    );
  }

  String _formatHour(int hour) {
    if (hour == 0) return '12 ${AppStrings.am.tr}';
    if (hour < 12) return '$hour ${AppStrings.am.tr}';
    if (hour == 12) return '12 ${AppStrings.pm.tr}';
    return '${hour - 12} ${AppStrings.pm.tr}';
  }
}
