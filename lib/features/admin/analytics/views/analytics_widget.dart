import 'package:lucide_icons/lucide_icons.dart';
import 'package:intl/intl.dart';
import 'package:vfoods/core/helpers/exports.dart';
import 'package:vfoods/features/admin/analytics/controller/analytics_controller.dart';
import 'package:vfoods/features/admin/analytics/views/widgets/metric_card_widget.dart';
import 'package:vfoods/features/admin/analytics/views/widgets/distribution_card_widget.dart';
import 'package:vfoods/features/admin/analytics/views/widgets/revenue_breakdown_card_widget.dart';
import 'package:vfoods/features/admin/analytics/views/widgets/top_selling_items_widget.dart';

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
        final topItems = dashboard?.topItems ?? [];
        final period = dashboard?.period;

        final totalRevenue = (summary?.totalRevenue ?? 0).toDouble();
        final totalOrders = (summary?.totalOrders ?? 0).toInt();
        final avgOrderValue = summary?.avgOrderValue ?? 0.0;
        final topItemRevenue = topItems.isNotEmpty
            ? (topItems.first.totalRevenue ?? 0).toDouble()
            : 0.0;
        final topItemName =
            topItems.isNotEmpty ? (topItems.first.itemName ?? 'N/A') : 'N/A';

        // Format period for display
        String periodText = AppStrings.thisPeriod;
        if (period?.start != null && period?.end != null) {
          final start = period!.start!;
          final end = period.end!;
          final now = DateTime.now();

          // Check if it's current month
          if (start.year == now.year &&
              start.month == now.month &&
              start.day == 1 &&
              end.month == now.month) {
            periodText = AppStrings.thisMonth;
          } else if (start.year == now.year &&
              start.month == 1 &&
              end.month == 12) {
            periodText = AppStrings.thisYear;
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
                        _buildMetricsCards(
                          totalRevenue,
                          totalOrders,
                          avgOrderValue,
                          topItemRevenue,
                          topItemName,
                          periodText,
                          comparison,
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
                        const Padding(
                          padding: EdgeInsets.only(bottom: 12),
                          child: Text(
                            AppStrings.timeBasedTrends,
                            style: TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.bold,
                              color: Color(0xFF1A1A1A),
                            ),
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
                                            child: _buildRevenueTrendSection(
                                                timeSeries, paymentMethods),
                                          ),
                                        if (timeSeries.isNotEmpty &&
                                            orderTimeSeries.isNotEmpty)
                                          const SizedBox(width: 16),
                                        if (orderTimeSeries.isNotEmpty)
                                          Expanded(
                                            child: _buildOrderTrendSection(
                                                orderTimeSeries, statusDist),
                                          ),
                                      ],
                                    )
                                  : Column(
                                      children: [
                                        if (timeSeries.isNotEmpty)
                                          _buildRevenueTrendSection(
                                              timeSeries, paymentMethods),
                                        if (timeSeries.isNotEmpty &&
                                            orderTimeSeries.isNotEmpty)
                                          const SizedBox(height: 16),
                                        if (orderTimeSeries.isNotEmpty)
                                          _buildOrderTrendSection(
                                              orderTimeSeries, statusDist),
                                      ],
                                    );
                            });
                          },
                        ),
                        const SizedBox(height: 16),

                        // Section: Menu Performance
                        const Padding(
                          padding: EdgeInsets.only(bottom: 12),
                          child: Text(
                            AppStrings.menuPerformance,
                            style: TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.bold,
                              color: Color(0xFF1A1A1A),
                            ),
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
                                            child: _buildTopSellingItemsSection(
                                                topItems),
                                          ),
                                        if (topItems.isNotEmpty &&
                                            categoryPerformance.isNotEmpty)
                                          const SizedBox(width: 16),
                                        if (categoryPerformance.isNotEmpty)
                                          Expanded(
                                            child:
                                                _buildCategoryPerformanceSection(
                                                    categoryPerformance),
                                          ),
                                      ],
                                    )
                                  : Column(
                                      children: [
                                        if (topItems.isNotEmpty)
                                          _buildTopSellingItemsSection(
                                              topItems),
                                        if (topItems.isNotEmpty &&
                                            categoryPerformance.isNotEmpty)
                                          const SizedBox(height: 16),
                                        if (categoryPerformance.isNotEmpty)
                                          _buildCategoryPerformanceSection(
                                              categoryPerformance),
                                      ],
                                    );
                            });
                          },
                        ),
                        const SizedBox(height: 16),

                        // Section: Payment & Financial Insights
                        const Padding(
                          padding: EdgeInsets.only(bottom: 12),
                          child: Text(
                            AppStrings.paymentFinancialInsights,
                            style: TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.bold,
                              color: Color(0xFF1A1A1A),
                            ),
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

                          return _buildPaymentStatsSection(
                              paymentMethods, metrics);
                        }),
                        const SizedBox(height: 16),

                        // Section: Business Hours Analysis
                        const Padding(
                          padding: EdgeInsets.only(bottom: 12),
                          child: Text(
                            AppStrings.businessHoursAnalysis,
                            style: TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.bold,
                              color: Color(0xFF1A1A1A),
                            ),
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

                          return _buildHourlyTrendsSection(
                              hourlyPattern, dayOfWeek, insights);
                        }),
                      ],
                    ),
                  ),

                  // Floating Date Filter
                  Positioned(
                    top: 12,
                    right: 12,
                    child: _buildHeaderWithFilter(context),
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

  // 📅 Header with Date Filter
  Widget _buildHeaderWithFilter(BuildContext context) {
    if (controller.selectedDateRange.value == null) return const SizedBox();

    final range = controller.selectedDateRange.value!;
    final start = DateFormat('MMM d').format(range.start);
    final end = DateFormat('MMM d').format(range.end);

    return HoverWidget(
      onTap: () async {
        final picked = await showDateRangePicker(
          context: context,
          firstDate: DateTime(2020),
          lastDate: DateTime.now(),
          initialDateRange: controller.selectedDateRange.value,
          builder: (context, child) {
            return Theme(
              data: Theme.of(context).copyWith(
                colorScheme: const ColorScheme.light(
                  primary: AppColors.primary,
                ),
              ),
              child: child!,
            );
          },
        );
        if (picked != null) {
          controller.updateDateRange(picked);
        }
      },
      builder: (isHovered) {
        return AnimatedContainer(
          duration: const Duration(milliseconds: 200),
          transform: isHovered
              ? (Matrix4.identity()..scale(1.05))
              : Matrix4.identity(),
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(
              color: isHovered
                  ? AppColors.primary
                  : AppColors.primary.withOpacity(0.2),
              width: 1.5,
            ),
            boxShadow: [
              BoxShadow(
                color: isHovered
                    ? AppColors.primary.withOpacity(0.1)
                    : Colors.black.withOpacity(0.08),
                blurRadius: isHovered ? 16 : 12,
                offset: isHovered ? const Offset(0, 6) : const Offset(0, 4),
              ),
            ],
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(
                LucideIcons.calendar,
                size: 18,
                color: AppColors.primary,
              ),
              const SizedBox(width: 8),
              Text(
                "$start - $end",
                style: const TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w600,
                  color: AppColors.primary,
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  // 📊 Metrics Cards (Compact)
  Widget _buildMetricsCards(
    double totalRevenue,
    int totalOrders,
    double avgOrderValue,
    double topItemRevenue,
    String topItemName,
    String periodText,
    dynamic comparison,
  ) {
    final revenueChange = comparison?.revenueChange ?? 0.0;
    final ordersChange = comparison?.ordersChange ?? 0.0;

    return Wrap(
      spacing: 12,
      runSpacing: 12,
      children: [
        _buildCompactMetricCard(
          title: AppStrings.revenue,
          value: '₹${_formatNumber(totalRevenue)}',
          subtitle: periodText,
          change: revenueChange,
          icon: LucideIcons.indianRupee,
          gradientColors: [const Color(0xFF667EEA), const Color(0xFF764BA2)],
        ),
        _buildCompactMetricCard(
          title: AppStrings.orders,
          value: totalOrders.toString(),
          subtitle: periodText,
          change: ordersChange,
          icon: LucideIcons.shoppingBag,
          gradientColors: [const Color(0xFF11998E), const Color(0xFF38EF7D)],
        ),
        _buildCompactMetricCard(
          title: AppStrings.avgValue,
          value: '₹${avgOrderValue.toStringAsFixed(0)}',
          subtitle: periodText,
          change: 0.0,
          icon: LucideIcons.trendingUp,
          gradientColors: [const Color(0xFFFF6B6B), const Color(0xFFFFE66D)],
        ),
        _buildCompactMetricCard(
          title: AppStrings.topItem,
          value: '₹${_formatNumber(topItemRevenue)}',
          subtitle: topItemName.length > 15
              ? '${topItemName.substring(0, 15)}...'
              : topItemName,
          change: 0.0,
          icon: LucideIcons.award,
          gradientColors: [const Color(0xFFFF9A56), const Color(0xFFFF6A88)],
        ),
      ],
    );
  }

  // 🎨 Compact Metric Card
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
                              '${change.abs().toStringAsFixed(1)}%',
                              style: const TextStyle(
                                color: Colors.white,
                                fontSize: 10,
                                fontWeight: FontWeight.w600,
                              ),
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
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 22,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      title,
                      style: TextStyle(
                        color: Colors.white.withOpacity(0.9),
                        fontSize: 12,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                    if (subtitle != null) ...[
                      const SizedBox(height: 2),
                      Text(
                        subtitle,
                        style: TextStyle(
                          color: Colors.white.withOpacity(0.7),
                          fontSize: 10,
                          fontWeight: FontWeight.w400,
                        ),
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
        _buildCompactDistributionCard(
          title: AppStrings.orderStatus,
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
        _buildCompactDistributionCard(
          title: AppStrings.paymentStatus,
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
          _buildCompactRevenueCard(revenueBreakdown),
      ],
    );
  }

  // 📊 Compact Distribution Card
  Widget _buildCompactDistributionCard({
    required String title,
    required IconData icon,
    required List<Map<String, dynamic>> items,
  }) {
    final total =
        items.fold<int>(0, (sum, item) => sum + (item['value'] as int));

    return Container(
      width: Helpers.isDesktop ? 320 : double.infinity,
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
              Icon(icon, size: 16, color: AppColors.primary),
              const SizedBox(width: 8),
              Text(
                title,
                style: const TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.bold,
                  color: Color(0xFF1A1A1A),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          if (items.isEmpty)
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 12),
              child: Text(
                AppStrings.noData,
                style: TextStyle(color: Colors.grey.shade400, fontSize: 12),
              ),
            )
          else
            ...items.map((item) {
              final percentage =
                  total > 0 ? (item['value'] / total * 100) : 0.0;
              return Padding(
                padding: const EdgeInsets.only(bottom: 10),
                child: Column(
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
                                color: item['color'],
                                shape: BoxShape.circle,
                              ),
                            ),
                            const SizedBox(width: 6),
                            Text(
                              item['label'],
                              style: const TextStyle(
                                fontSize: 12,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ],
                        ),
                        Text(
                          '${item['value']} (${percentage.toStringAsFixed(0)}%)',
                          style: TextStyle(
                            fontSize: 11,
                            fontWeight: FontWeight.w600,
                            color: Colors.grey.shade600,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 4),
                    ClipRRect(
                      borderRadius: BorderRadius.circular(2),
                      child: LinearProgressIndicator(
                        value: percentage / 100,
                        backgroundColor: Colors.grey.shade200,
                        valueColor:
                            AlwaysStoppedAnimation<Color>(item['color']),
                        minHeight: 6,
                      ),
                    ),
                  ],
                ),
              );
            }),
        ],
      ),
    );
  }

  // 💰 Compact Revenue Card
  Widget _buildCompactRevenueCard(dynamic revenueBreakdown) {
    final items = [
      {
        'label': AppStrings.subtotalLabel,
        'value': (revenueBreakdown.subTotal ?? 0).toDouble(),
        'color': const Color(0xFF3B82F6),
      },
      {
        'label': AppStrings.taxesLabel,
        'value': (revenueBreakdown.taxes ?? 0).toDouble(),
        'color': const Color(0xFFEF4444),
      },
      {
        'label': AppStrings.serviceLabel,
        'value': (revenueBreakdown.serviceCharge ?? 0).toDouble(),
        'color': const Color(0xFFF59E0B),
      },
      {
        'label': AppStrings.discountLabel,
        'value': (revenueBreakdown.discount ?? 0).toDouble(),
        'color': const Color(0xFF10B981),
      },
    ];

    return Container(
      width: Helpers.isDesktop ? 320 : double.infinity,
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
              Icon(LucideIcons.pieChart, size: 16, color: AppColors.primary),
              SizedBox(width: 8),
              Text(
                AppStrings.revenueBreakdown,
                style: TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.bold,
                  color: Color(0xFF1A1A1A),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          ...items.map((item) {
            return Padding(
              padding: const EdgeInsets.only(bottom: 10),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Row(
                    children: [
                      Container(
                        width: 8,
                        height: 8,
                        decoration: BoxDecoration(
                          color: item['color'] as Color,
                          shape: BoxShape.circle,
                        ),
                      ),
                      const SizedBox(width: 6),
                      Text(
                        item['label'] as String,
                        style: const TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ],
                  ),
                  Text(
                    '₹${_formatNumber(item['value'] as double)}',
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.bold,
                      color: item['color'] as Color,
                    ),
                  ),
                ],
              ),
            );
          }),
        ],
      ),
    );
  }

  // 🏆 Top Selling Items (Compact)
  Widget _buildTopSellingItemsSection(List<dynamic> topItems) {
    // Show only top 5 items
    final displayItems = topItems.take(5).toList();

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
              Icon(LucideIcons.trophy, size: 16, color: Color(0xFFFFD700)),
              SizedBox(width: 8),
              Text(
                AppStrings.topSellingItems,
                style: TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.bold,
                  color: Color(0xFF1A1A1A),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          if (displayItems.isEmpty)
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 20),
              child: Center(
                child: Text(
                  AppStrings.noItemsSoldYet,
                  style: TextStyle(
                    color: Colors.grey.shade400,
                    fontSize: 12,
                  ),
                ),
              ),
            )
          else
            ...displayItems.asMap().entries.map((entry) {
              final index = entry.key;
              final item = entry.value;
              return _buildCompactTopItemRow(
                rank: index + 1,
                name: item.itemName ?? AppStrings.unknown,
                quantity: item.totalQuantity ?? 0,
                revenue: (item.totalRevenue ?? 0).toDouble(),
              );
            }),
        ],
      ),
    );
  }

  // 📊 Compact Top Item Row
  Widget _buildCompactTopItemRow({
    required int rank,
    required String name,
    required int quantity,
    required double revenue,
  }) {
    Color rankColor;
    if (rank == 1) {
      rankColor = const Color(0xFFFFD700);
    } else if (rank == 2) {
      rankColor = const Color(0xFFC0C0C0);
    } else if (rank == 3) {
      rankColor = const Color(0xFFCD7F32);
    } else {
      rankColor = Colors.grey.shade400;
    }

    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      padding: const EdgeInsets.all(10),
      decoration: BoxDecoration(
        color: rank <= 3 ? rankColor.withOpacity(0.05) : Colors.grey.shade50,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(
          color: rank <= 3 ? rankColor.withOpacity(0.2) : Colors.grey.shade200,
        ),
      ),
      child: Row(
        children: [
          Container(
            width: 24,
            height: 24,
            decoration: BoxDecoration(
              color: rankColor.withOpacity(0.2),
              borderRadius: BorderRadius.circular(6),
            ),
            child: Center(
              child: Text(
                '$rank',
                style: TextStyle(
                  fontSize: 11,
                  fontWeight: FontWeight.bold,
                  color: rankColor,
                ),
              ),
            ),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              name,
              style: const TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.w600,
              ),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
          ),
          const SizedBox(width: 8),
          Row(
            children: [
              Text(
                '${AppStrings.qty}: ',
                style: TextStyle(
                  fontSize: 10,
                  color: Colors.grey.shade600,
                  fontWeight: FontWeight.w500,
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                decoration: BoxDecoration(
                  color: AppColors.primary.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Text(
                  '$quantity',
                  style: const TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.w600,
                    color: AppColors.primary,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(width: 8),
          Text(
            '₹${_formatNumber(revenue)}',
            style: const TextStyle(
              fontSize: 13,
              fontWeight: FontWeight.bold,
              color: Color(0xFF10B981),
            ),
          ),
        ],
      ),
    );
  }

  // 🎨 Helper Methods
  String _formatNumber(double number) {
    if (number >= 10000000) {
      return '${(number / 10000000).toStringAsFixed(1)}${AppStrings.cr}';
    } else if (number >= 100000) {
      return '${(number / 100000).toStringAsFixed(1)}${AppStrings.lakh}';
    } else if (number >= 1000) {
      return '${(number / 1000).toStringAsFixed(1)}${AppStrings.thousand}';
    }
    return number.toStringAsFixed(0);
  }

  String _formatStatus(String status) {
    final formatted = status
        .split('_')
        .map((word) => word[0].toUpperCase() + word.substring(1))
        .join(' ');
    // Shorten common statuses
    if (formatted == AppStrings.preparing) return AppStrings.prep;
    if (formatted == AppStrings.completed) return AppStrings.done;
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

  // 📊 Category Performance Section
  Widget _buildCategoryPerformanceSection(List<dynamic> categories) {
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
              Icon(LucideIcons.barChart3, size: 16, color: AppColors.primary),
              SizedBox(width: 8),
              Text(
                AppStrings.categoryPerformance,
                style: TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.bold,
                  color: Color(0xFF1A1A1A),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          ...categories.map((category) {
            return Padding(
              padding: const EdgeInsets.only(bottom: 10),
              child: Row(
                children: [
                  Container(
                    width: 8,
                    height: 8,
                    decoration: BoxDecoration(
                      color: _getCategoryColor(categories.indexOf(category)),
                      shape: BoxShape.circle,
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      category.categoryName ?? AppStrings.unknown,
                      style: const TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                  Row(
                    children: [
                      Text(
                        '${AppStrings.sold}: ',
                        style: TextStyle(
                          fontSize: 10,
                          color: Colors.grey.shade600,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                      Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 8, vertical: 4),
                        decoration: BoxDecoration(
                          color: Colors.blue.shade50,
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Text(
                          '${category.totalQuantity ?? 0}',
                          style: TextStyle(
                            fontSize: 11,
                            fontWeight: FontWeight.w600,
                            color: Colors.blue.shade700,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(width: 8),
                  Row(
                    children: [
                      Text(
                        '${AppStrings.revenue}: ',
                        style: TextStyle(
                          fontSize: 10,
                          color: Colors.grey.shade600,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                      Text(
                        '₹${_formatNumber((category.totalRevenue ?? 0).toDouble())}',
                        style: const TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.bold,
                          color: Color(0xFF10B981),
                        ),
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

  Color _getCategoryColor(int index) {
    final colors = [
      const Color(0xFF667EEA),
      const Color(0xFF11998E),
      const Color(0xFFFF6B6B),
      const Color(0xFFFF9A56),
      const Color(0xFF3B82F6),
      const Color(0xFFF59E0B),
    ];
    return colors[index % colors.length];
  }

  // 📈 Revenue Trend Section
  Widget _buildRevenueTrendSection(
    List<dynamic> timeSeries,
    List<dynamic> paymentMethods,
  ) {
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
              const Row(
                children: [
                  Icon(LucideIcons.trendingUp,
                      size: 16, color: AppColors.primary),
                  SizedBox(width: 8),
                  Text(
                    AppStrings.revenueTrend,
                    style: TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.bold,
                      color: Color(0xFF1A1A1A),
                    ),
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
                            style: TextStyle(
                              fontSize: 10,
                              color: Colors.grey.shade600,
                            ),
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
                            '₹${_formatNumber(revenue)}',
                            style: TextStyle(
                              fontSize: 9,
                              color: Colors.grey.shade600,
                              fontWeight: FontWeight.w600,
                            ),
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
                          style: TextStyle(
                            fontSize: 11,
                            color: Colors.grey.shade600,
                            fontWeight: FontWeight.w500,
                          ),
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
                            style: TextStyle(
                              fontSize: 11,
                              fontWeight: FontWeight.w600,
                              color: _getPaymentMethodColor(method.id ?? ''),
                            ),
                          ),
                          const SizedBox(width: 6),
                          Text(
                            '₹${_formatNumber((method.totalRevenue ?? 0).toDouble())}',
                            style: TextStyle(
                              fontSize: 11,
                              fontWeight: FontWeight.bold,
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

  // 📦 Order Trends Section
  Widget _buildOrderTrendSection(
    List<dynamic> timeSeries,
    List<dynamic> statusDistribution,
  ) {
    // Group orders by date
    final Map<String, Map<String, int>> groupedData = {};

    for (var item in timeSeries) {
      final date = item.id?.date;
      final status = item.id?.status ?? 'unknown';
      final count = item.count ?? 0;

      if (date != null) {
        final key = '${date.year}-${date.month}-${date.day}';
        groupedData[key] ??= {'day': date.day ?? 0};
        groupedData[key]![status] = count;
      }
    }

    // Convert to sorted list and take last 14 days
    final sortedDates = groupedData.keys.toList()..sort();
    final displayDates = sortedDates.length > 14
        ? sortedDates.sublist(sortedDates.length - 14)
        : sortedDates;

    // Calculate max total orders for scaling
    int maxOrders = 0;
    for (var dateKey in displayDates) {
      final data = groupedData[dateKey]!;
      final total = (data['delivered'] ?? 0) +
          (data['completed'] ?? 0) +
          (data['pending'] ?? 0) +
          (data['preparing'] ?? 0);
      if (total > maxOrders) maxOrders = total;
    }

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
              const Row(
                children: [
                  Icon(LucideIcons.package, size: 16, color: AppColors.primary),
                  SizedBox(width: 8),
                  Text(
                    AppStrings.orderTrends,
                    style: TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.bold,
                      color: Color(0xFF1A1A1A),
                    ),
                  ),
                ],
              ),
              if (statusDistribution.isNotEmpty)
                Row(
                  children: statusDistribution.map<Widget>((status) {
                    return Padding(
                      padding: const EdgeInsets.only(left: 12),
                      child: Row(
                        children: [
                          Container(
                            width: 8,
                            height: 8,
                            decoration: BoxDecoration(
                              color: _getStatusColor(status.id ?? ''),
                              shape: BoxShape.circle,
                            ),
                          ),
                          const SizedBox(width: 4),
                          Text(
                            _formatStatus(status.id ?? ''),
                            style: TextStyle(
                              fontSize: 10,
                              color: Colors.grey.shade600,
                            ),
                          ),
                        ],
                      ),
                    );
                  }).toList(),
                ),
            ],
          ),
          const SizedBox(height: 14),
          // Order Count Chart
          SizedBox(
            height: 180,
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.end,
              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
              children: displayDates.map<Widget>((dateKey) {
                final data = groupedData[dateKey]!;
                final day = data['day'] ?? 0;
                final delivered = data['delivered'] ?? 0;
                final completed = data['completed'] ?? 0;
                final pending = data['pending'] ?? 0;
                final preparing = data['preparing'] ?? 0;
                final total = delivered + completed + pending + preparing;

                return Expanded(
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 2),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.end,
                      children: [
                        if (total > 0)
                          Text(
                            '$total',
                            style: TextStyle(
                              fontSize: 9,
                              color: Colors.grey.shade600,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        const SizedBox(height: 4),
                        // Stacked bar
                        Container(
                          width: double.infinity,
                          height: maxOrders > 0 ? (total / maxOrders) * 140 : 0,
                          decoration: const BoxDecoration(
                            borderRadius: BorderRadius.vertical(
                              top: Radius.circular(4),
                            ),
                          ),
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.end,
                            children: [
                              if (preparing > 0)
                                Container(
                                  height: (preparing / total) *
                                      (total / maxOrders) *
                                      140,
                                  color: _getStatusColor('preparing'),
                                ),
                              if (pending > 0)
                                Container(
                                  height: (pending / total) *
                                      (total / maxOrders) *
                                      140,
                                  color: _getStatusColor('pending'),
                                ),
                              if (completed > 0)
                                Container(
                                  height: (completed / total) *
                                      (total / maxOrders) *
                                      140,
                                  color: _getStatusColor('completed'),
                                ),
                              if (delivered > 0)
                                Container(
                                  height: (delivered / total) *
                                      (total / maxOrders) *
                                      140,
                                  color: _getStatusColor('delivered'),
                                ),
                            ],
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          '$day',
                          style: TextStyle(
                            fontSize: 11,
                            color: Colors.grey.shade600,
                            fontWeight: FontWeight.w500,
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

  // 💳 Payment Statistics Section
  Widget _buildPaymentStatsSection(
    List<dynamic> paymentMethods,
    dynamic metrics,
  ) {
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
                'Payment Statistics',
                style: TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.bold,
                  color: Color(0xFF1A1A1A),
                ),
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
                      'Completion Rate',
                      style: TextStyle(
                        fontSize: 11,
                        color: Colors.grey.shade600,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      '${completionRate.toStringAsFixed(1)}%',
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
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
                      'Pending: $pendingCount',
                      style: TextStyle(
                        fontSize: 10,
                        color: Colors.grey.shade600,
                      ),
                    ),
                    Text(
                      '₹${_formatNumber(pendingAmount)}',
                      style: const TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                        color: Color(0xFFF59E0B),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(height: 12),
          // Payment Methods
          ...paymentMethods.map((method) {
            final methodName = method.method ?? 'Unknown';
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
                            style: const TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                          const SizedBox(width: 8),
                          Text(
                            '($count)',
                            style: TextStyle(
                              fontSize: 10,
                              color: Colors.grey.shade600,
                            ),
                          ),
                        ],
                      ),
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.end,
                        children: [
                          Text(
                            '₹${_formatNumber(amount)}',
                            style: const TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.bold,
                              color: Color(0xFF10B981),
                            ),
                          ),
                          Text(
                            'Avg: ₹${_formatNumber(avgValue)}',
                            style: TextStyle(
                              fontSize: 9,
                              color: Colors.grey.shade600,
                            ),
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

  // ⏰ Hourly Trends Section (Responsive)
  Widget _buildHourlyTrendsSection(
    List<dynamic> hourlyPattern,
    List<dynamic> dayOfWeek,
    dynamic insights,
  ) {
    final isDesktop = MediaQuery.of(Get.context!).size.width > 768;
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
                      const Text(
                        'Peak Hour',
                        style: TextStyle(
                          fontSize: 11,
                          color: Colors.white70,
                        ),
                      ),
                      Text(
                        '${_formatHour(peakHour)} - $peakOrders orders',
                        style: const TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                          color: Colors.white,
                        ),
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
          const Row(
            children: [
              Icon(LucideIcons.clock, size: 16, color: AppColors.primary),
              SizedBox(width: 8),
              Text(
                'Hourly Pattern',
                style: TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.bold,
                  color: Color(0xFF1A1A1A),
                ),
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
                            style: TextStyle(
                              fontSize: 7,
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
                          '${hour}h',
                          style: TextStyle(
                            fontSize: 8,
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
          const Row(
            children: [
              Icon(LucideIcons.calendar, size: 16, color: AppColors.primary),
              SizedBox(width: 8),
              Text(
                'Day of Week',
                style: TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.bold,
                  color: Color(0xFF1A1A1A),
                ),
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
                final shortName = dayName.substring(0, 3);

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
                                style: TextStyle(
                                  fontSize: 8,
                                  color: Colors.grey.shade600,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                              Text(
                                '₹${_formatNumber(revenue)}',
                                style: TextStyle(
                                  fontSize: 6,
                                  color: Colors.grey.shade500,
                                ),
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
                          style: TextStyle(
                            fontSize: 10,
                            color: Colors.grey.shade600,
                            fontWeight: FontWeight.w500,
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

  String _formatHour(int hour) {
    if (hour == 0) return '12 AM';
    if (hour < 12) return '$hour AM';
    if (hour == 12) return '12 PM';
    return '${hour - 12} PM';
  }
}
