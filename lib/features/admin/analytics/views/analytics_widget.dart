import 'package:lucide_icons/lucide_icons.dart';
import 'package:intl/intl.dart';
import 'package:vfoods/core/helpers/exports.dart';
import 'package:vfoods/features/admin/analytics/controller/analytics_controller.dart';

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
        final topItems = dashboard?.topItems ?? [];
        final comparison = dashboard?.comparison;
        final statusDistribution = dashboard?.statusDistribution ?? [];
        final paymentStatus = dashboard?.paymentStatus ?? [];

        final totalRevenue = (summary?.totalRevenue ?? 0).toDouble();
        final totalOrders = (summary?.totalOrders ?? 0).toInt();
        final avgOrderValue = summary?.avgOrderValue ?? 0.0;
        final activeTables = statusDistribution
                .firstWhereOrNull((e) => e.id == 'pending')
                ?.count ??
            0;

        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            if (Helpers.isDesktop) const AdminHeaderWidget(),
            _buildHeaderWithFilter(context),
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(16.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // 🎯 Key Metrics Cards
                    _buildMetricsCards(
                      totalRevenue,
                      totalOrders,
                      avgOrderValue,
                      activeTables,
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

                    // 🏆 Top Selling Items (Compact)
                    _buildTopSellingItemsSection(topItems),
                  ],
                ),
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

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      decoration: BoxDecoration(
        color: Colors.white,
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.03),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          const Text(
            'Analytics Dashboard',
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.bold,
              color: Color(0xFF1A1A1A),
            ),
          ),
          InkWell(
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
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
              decoration: BoxDecoration(
                color: AppColors.primary.withOpacity(0.1),
                borderRadius: BorderRadius.circular(8),
                border: Border.all(
                  color: AppColors.primary.withOpacity(0.3),
                ),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Icon(
                    LucideIcons.calendar,
                    size: 16,
                    color: AppColors.primary,
                  ),
                  const SizedBox(width: 6),
                  Text(
                    "$start - $end",
                    style: const TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                      color: AppColors.primary,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  // 📊 Metrics Cards (Compact)
  Widget _buildMetricsCards(
    double totalRevenue,
    int totalOrders,
    double avgOrderValue,
    int activeTables,
    dynamic comparison,
  ) {
    final revenueChange = comparison?.revenueChange ?? 0.0;
    final ordersChange = comparison?.ordersChange ?? 0.0;

    return Wrap(
      spacing: 12,
      runSpacing: 12,
      children: [
        _buildCompactMetricCard(
          title: 'Revenue',
          value: '₹${_formatNumber(totalRevenue)}',
          change: revenueChange,
          icon: LucideIcons.indianRupee,
          gradientColors: [const Color(0xFF667EEA), const Color(0xFF764BA2)],
        ),
        _buildCompactMetricCard(
          title: 'Orders',
          value: totalOrders.toString(),
          change: ordersChange,
          icon: LucideIcons.shoppingBag,
          gradientColors: [const Color(0xFF11998E), const Color(0xFF38EF7D)],
        ),
        _buildCompactMetricCard(
          title: 'Avg Value',
          value: '₹${avgOrderValue.toStringAsFixed(0)}',
          change: 0.0,
          icon: LucideIcons.trendingUp,
          gradientColors: [const Color(0xFFFF6B6B), const Color(0xFFFFE66D)],
        ),
        _buildCompactMetricCard(
          title: 'Tables',
          value: activeTables.toString(),
          change: 0.0,
          icon: LucideIcons.users,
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
  }) {
    final isPositive = change >= 0;
    final hasChange = change != 0.0;

    return Container(
      width: Helpers.isDesktop ? 260 : (Get.width - 44) / 2,
      height: 110,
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
          title: 'Order Status',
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
          title: 'Payment',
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
                'No data',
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
        'label': 'Subtotal',
        'value': (revenueBreakdown.subTotal ?? 0).toDouble(),
        'color': const Color(0xFF3B82F6),
      },
      {
        'label': 'Taxes',
        'value': (revenueBreakdown.taxes ?? 0).toDouble(),
        'color': const Color(0xFFEF4444),
      },
      {
        'label': 'Service',
        'value': (revenueBreakdown.serviceCharge ?? 0).toDouble(),
        'color': const Color(0xFFF59E0B),
      },
      {
        'label': 'Discount',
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
                'Revenue Breakdown',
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
                'Top Selling Items',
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
                  'No items sold yet',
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
                name: item.itemName ?? 'Unknown',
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
      return '${(number / 10000000).toStringAsFixed(1)}Cr';
    } else if (number >= 100000) {
      return '${(number / 100000).toStringAsFixed(1)}L';
    } else if (number >= 1000) {
      return '${(number / 1000).toStringAsFixed(1)}K';
    }
    return number.toStringAsFixed(0);
  }

  String _formatStatus(String status) {
    final formatted = status
        .split('_')
        .map((word) => word[0].toUpperCase() + word.substring(1))
        .join(' ');
    // Shorten common statuses
    if (formatted == 'Preparing') return 'Prep';
    if (formatted == 'Completed') return 'Done';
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
