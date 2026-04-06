import 'package:vfoods/core/helpers/exports.dart';
import 'package:vfoods/features/admin/analytics/controller/analytics_controller.dart';
import 'package:vfoods/features/admin/analytics/views/widgets/metrics_cards_widget.dart';
import 'package:vfoods/features/admin/analytics/views/widgets/distribution_card_widget.dart';
import 'package:vfoods/features/admin/analytics/views/widgets/revenue_breakdown_card_widget.dart';
import 'package:vfoods/features/admin/analytics/views/widgets/top_selling_items_widget.dart';
import 'package:vfoods/features/admin/analytics/views/widgets/category_performance_widget.dart';
import 'package:vfoods/features/admin/analytics/views/widgets/revenue_trend_widget.dart';
import 'package:vfoods/features/admin/analytics/views/widgets/order_trend_widget.dart';
import 'package:vfoods/features/admin/analytics/views/widgets/payment_stats_widget.dart';
import 'package:vfoods/features/admin/analytics/views/widgets/hourly_trends_widget.dart';
import 'package:vfoods/features/admin/analytics/views/widgets/date_filter_widget.dart';
import 'package:lucide_icons/lucide_icons.dart';

class AnalyticsWidget extends GetView<AnalyticsController> {
  const AnalyticsWidget({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF8F9FA),
      body: Obx(() {
        if (controller.isLoading.value &&
            controller.dashboardResponse.value == null) {
          return _buildLoadingSkeleton();
        }

        final dashboard = controller.dashboardResponse.value?.data;
        final summary = dashboard?.summary;
        final comparison = dashboard?.comparison;
        final statusDistribution = dashboard?.statusDistribution ?? [];
        final paymentStatus = dashboard?.paymentStatus ?? [];
        final period = dashboard?.period;

        final totalRevenue = (summary?.totalRevenue ?? 0).toDouble();
        final totalOrders = (summary?.totalOrders ?? 0).toInt();
        final avgOrderValue = summary?.avgOrderValue ?? 0.0;
        final topItemRevenue = (dashboard?.topItems?.isNotEmpty ?? false)
            ? (dashboard!.topItems!.first.totalRevenue ?? 0).toDouble()
            : 0.0;
        final topItemName = (dashboard?.topItems?.isNotEmpty ?? false)
            ? (dashboard!.topItems!.first.itemName ??
                AppStrings.notAvailable.tr)
            : AppStrings.notAvailable.tr;

        // Format period for display
        String periodText = AppStrings.thisPeriod.tr;
        if (period?.start != null && period?.end != null) {
          final start = period!.start!;
          final end = period.end!;
          final now = DateTime.now();

          // Check if it's current month
          if (start.year == now.year &&
              start.month == now.month &&
              start.day == 1 &&
              end.month == now.month) {
            periodText = AppStrings.thisMonth.tr;
          } else if (start.year == now.year &&
              start.month == 1 &&
              end.month == 12) {
            periodText = AppStrings.thisYear.tr;
          } else {
            periodText =
                '${start.day}/${start.month} - ${end.day}/${end.month}';
          }
        }

        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            if (Helpers.isDesktop)
              const AdminHeaderWidget(showBackButton: false),
            Expanded(
              child: Stack(
                children: [
                  // Main Content
                  SingleChildScrollView(
                    padding: const EdgeInsets.all(16.0),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        // 🎯 Key Metrics Cards
                        MetricsCardsWidget(
                          totalRevenue: totalRevenue,
                          totalOrders: totalOrders,
                          avgOrderValue: avgOrderValue,
                          topItemRevenue: topItemRevenue,
                          topItemName: topItemName,
                          periodText: periodText,
                          comparison: comparison,
                        ),
                        const SizedBox(height: 16),

                        // 📊 Combined Row: Distribution + Revenue Breakdown
                        _buildCombinedRow(
                          statusDistribution,
                          paymentStatus,
                          summary?.revenueBreakdown,
                        ),
                        const SizedBox(height: 16),

                        // Section: Time-based Trends
                        Padding(
                          padding: const EdgeInsets.only(bottom: 12),
                          child: Text(
                            AppStrings.timeBasedTrends.tr,
                            style: f16BoldBlack,
                          ),
                        ),

                        // 📈 Revenue & Order Trends (Responsive 2-Column)
                        LayoutBuilder(
                          builder: (context, constraints) {
                            final isDesktop = constraints.maxWidth > 768;

                            return Obx(() {
                              final revenueData = controller
                                  .revenueAnalyticsResponse.value?.data;
                              final timeSeries = revenueData?.timeSeries ?? [];
                              final paymentMethods =
                                  revenueData?.paymentMethodRevenue ?? [];

                              final orderData =
                                  controller.orderAnalyticsResponse.value?.data;
                              final orderTimeSeries =
                                  orderData?.timeSeries ?? [];
                              final statusDist =
                                  orderData?.statusDistribution ?? [];

                              if (timeSeries.isEmpty &&
                                  orderTimeSeries.isEmpty) {
                                return const SizedBox.shrink();
                              }

                              return isDesktop
                                  ? Row(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        if (timeSeries.isNotEmpty)
                                          Expanded(
                                            child: RevenueTrendWidget(
                                              timeSeries: timeSeries,
                                              paymentMethods: paymentMethods,
                                              formatNumber: _formatNumber,
                                            ),
                                          ),
                                        if (timeSeries.isNotEmpty &&
                                            orderTimeSeries.isNotEmpty)
                                          const SizedBox(width: 16),
                                        if (orderTimeSeries.isNotEmpty)
                                          Expanded(
                                            child: OrderTrendWidget(
                                              timeSeries: orderTimeSeries,
                                              statusDistribution: statusDist,
                                            ),
                                          ),
                                      ],
                                    )
                                  : Column(
                                      children: [
                                        if (timeSeries.isNotEmpty)
                                          RevenueTrendWidget(
                                            timeSeries: timeSeries,
                                            paymentMethods: paymentMethods,
                                            formatNumber: _formatNumber,
                                          ),
                                        if (timeSeries.isNotEmpty &&
                                            orderTimeSeries.isNotEmpty)
                                          const SizedBox(height: 16),
                                        if (orderTimeSeries.isNotEmpty)
                                          OrderTrendWidget(
                                            timeSeries: orderTimeSeries,
                                            statusDistribution: statusDist,
                                          ),
                                      ],
                                    );
                            });
                          },
                        ),
                        const SizedBox(height: 16),

                        // Section: Menu Performance
                        Padding(
                          padding: const EdgeInsets.only(bottom: 12),
                          child: Text(
                            AppStrings.menuPerformance.tr,
                            style: f16BoldBlack,
                          ),
                        ),

                        // 🏆 Top Items & Category Performance (Responsive 2-Column)
                        LayoutBuilder(
                          builder: (context, constraints) {
                            final isDesktop = constraints.maxWidth > 768;

                            return Obx(() {
                              final menuData =
                                  controller.menuAnalysisResponse.value?.data;
                              final topItems = menuData?.topItems ?? [];
                              final categoryPerformance =
                                  menuData?.categoryPerformance ?? [];

                              if (topItems.isEmpty &&
                                  categoryPerformance.isEmpty) {
                                return const SizedBox.shrink();
                              }

                              return isDesktop
                                  ? Row(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        if (topItems.isNotEmpty)
                                          Expanded(
                                            child: TopSellingItemsWidget(
                                              topItems: topItems,
                                              formatNumber: _formatNumber,
                                            ),
                                          ),
                                        if (topItems.isNotEmpty &&
                                            categoryPerformance.isNotEmpty)
                                          const SizedBox(width: 16),
                                        if (categoryPerformance.isNotEmpty)
                                          Expanded(
                                            child: CategoryPerformanceWidget(
                                              categories: categoryPerformance,
                                              formatNumber: _formatNumber,
                                            ),
                                          ),
                                      ],
                                    )
                                  : Column(
                                      children: [
                                        if (topItems.isNotEmpty)
                                          TopSellingItemsWidget(
                                            topItems: topItems,
                                            formatNumber: _formatNumber,
                                          ),
                                        if (topItems.isNotEmpty &&
                                            categoryPerformance.isNotEmpty)
                                          const SizedBox(height: 16),
                                        if (categoryPerformance.isNotEmpty)
                                          CategoryPerformanceWidget(
                                            categories: categoryPerformance,
                                            formatNumber: _formatNumber,
                                          ),
                                      ],
                                    );
                            });
                          },
                        ),
                        const SizedBox(height: 16),

                        // Section: Payment & Financial Insights
                        Padding(
                          padding: const EdgeInsets.only(bottom: 12),
                          child: Text(
                            AppStrings.paymentFinancialInsights.tr,
                            style: f16BoldBlack,
                          ),
                        ),

                        // 💳 Payment Statistics
                        Obx(() {
                          final paymentData =
                              controller.paymentStatsResponse.value?.data;
                          final paymentMethods =
                              paymentData?.paymentMethodStats ?? [];
                          final metrics = paymentData?.metrics;

                          if (paymentMethods.isEmpty) {
                            return const SizedBox.shrink();
                          }

                          return PaymentStatsWidget(
                            paymentMethods: paymentMethods,
                            metrics: metrics,
                            formatNumber: _formatNumber,
                          );
                        }),
                        const SizedBox(height: 16),

                        // Section: Business Hours Analysis
                        Padding(
                          padding: const EdgeInsets.only(bottom: 12),
                          child: Text(
                            AppStrings.businessHoursAnalysis.tr,
                            style: f16BoldBlack,
                          ),
                        ),

                        // ⏰ Hourly Trends
                        Obx(() {
                          final hourlyData =
                              controller.hourlyTrendsResponse.value?.data;
                          final hourlyPattern = hourlyData?.hourlyData ?? [];
                          final dayOfWeek = hourlyData?.dayOfWeekData ?? [];
                          final insights = hourlyData?.insights;

                          if (hourlyPattern.isEmpty && dayOfWeek.isEmpty) {
                            return const SizedBox.shrink();
                          }

                          return HourlyTrendsWidget(
                            hourlyPattern: hourlyPattern,
                            dayOfWeek: dayOfWeek,
                            insights: insights,
                            formatNumber: _formatNumber,
                          );
                        }),
                      ],
                    ),
                  ),

                  // Floating Date Filter
                  Positioned(
                    top: 12,
                    right: 12,
                    child: Obx(() => DateFilterWidget(
                          dateRange: controller.selectedDateRange.value,
                          onDateRangeChanged: controller.updateDateRange,
                        )),
                  ),
                ],
              ),
            ),
          ],
        );
      }),
    );
  }

  // 🎨 Loading Skeleton
  Widget _buildLoadingSkeleton() {
    return Container(
      color: const Color(0xFFF8F9FA),
      padding: const EdgeInsets.all(16),
      child: Column(
        children: [
          Wrap(
            spacing: 12,
            runSpacing: 12,
            children: List.generate(
              4,
              (index) => Container(
                width: Helpers.isDesktop ? 260 : double.infinity,
                height: 110,
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(12),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withOpacity(0.05),
                      blurRadius: 8,
                      offset: const Offset(0, 2),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  // 📊 Combined Row (Distribution + Revenue)
  Widget _buildCombinedRow(
    List<dynamic> statusDistribution,
    List<dynamic> paymentStatus,
    dynamic revenueBreakdown,
  ) {
    return Wrap(
      spacing: 12,
      runSpacing: 12,
      children: [
        // Order Status
        DistributionCardWidget(
          title: AppStrings.orderStatus.tr,
          icon: LucideIcons.pieChart,
          items: statusDistribution.map((e) {
            return {
              'label': _formatStatus(e.id ?? ''),
              'value': e.count ?? 0,
              'color': _getStatusColor(e.id ?? ''),
            };
          }).toList(),
        ),
        // Payment Status
        DistributionCardWidget(
          title: AppStrings.paymentStatus.tr,
          icon: LucideIcons.creditCard,
          items: paymentStatus.map((e) {
            return {
              'label': _formatStatus(e.id ?? ''),
              'value': e.count ?? 0,
              'color': _getPaymentColor(e.id ?? ''),
            };
          }).toList(),
        ),
        // Revenue Breakdown
        if (revenueBreakdown != null)
          RevenueBreakdownCardWidget(
            revenueBreakdown: revenueBreakdown,
            formatNumber: _formatNumber,
          ),
      ],
    );
  }

  // 🎨 Helper Methods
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

  String _formatStatus(String status) {
    if (status.isEmpty) return AppStrings.notAvailable.tr;
    final formatted = status
        .split('_')
        .where((word) => word.isNotEmpty)
        .map((word) => word[0].toUpperCase() + word.substring(1))
        .join(AppStrings.space.tr);
    // Shorten common statuses
    if (formatted == AppStrings.preparing.tr) return AppStrings.prep.tr;
    if (formatted == AppStrings.completed.tr) return AppStrings.done.tr;
    return formatted;
  }

  Color _getStatusColor(String status) {
    switch (status.toLowerCase()) {
      case 'pending':
        return const Color(0xFFF59E0B);
      case 'preparing':
        return const Color(0xFF3B82F6);
      case 'ready':
        return const Color(0xFF10B981);
      case 'completed':
        return const Color(0xFF059669);
      case 'cancelled':
        return const Color(0xFFEF4444);
      default:
        return Colors.grey;
    }
  }

  Color _getPaymentColor(String status) {
    switch (status.toLowerCase()) {
      case 'paid':
        return const Color(0xFF10B981);
      case 'pending':
        return const Color(0xFFF59E0B);
      case 'failed':
        return const Color(0xFFEF4444);
      default:
        return Colors.grey;
    }
  }
}
