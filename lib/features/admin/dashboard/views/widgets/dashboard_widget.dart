import 'package:vfoods/core/helpers/exports.dart';
import 'package:vfoods/features/admin/menu/menu_controller.dart';
import 'package:vfoods/features/admin/menu/views/admin_menu.dart';
import 'package:vfoods/features/admin/orders/orders.dart';
import 'package:vfoods/features/admin/tables/controller/tables_controller.dart';
import 'package:vfoods/features/admin/tables/tables.dart';
import 'package:vfoods/features/admin/analytics/controller/analytics_controller.dart';
import '../../../categories/views/categories.dart';
import '../../../orders/controller/admin_order_controller.dart';

class DashboardWidget extends GetView<DashboardController> {
  final bool isDesktop;
  const DashboardWidget({super.key, this.isDesktop = false});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.white,
      body: LayoutBuilder(builder: (context, constraints) {
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            isDesktop
                ? const AdminHeaderWidget(showBackButton: false)
                : const SizedBox.shrink(),
            Expanded(
              child: SingleChildScrollView(
                padding:
                    const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _ordersMetricsGrid(constraints.maxWidth),
                    Helpers.isDesktop ? verticalSpace15 : verticalSpace10,
                    _buildSectionTitle(AppStrings.inventoryManagement),
                    Helpers.isDesktop ? verticalSpace8 : verticalSpace5,
                    _inventoryMetricsGrid(constraints.maxWidth),
                    Helpers.isDesktop ? verticalSpace15 : verticalSpace10,
                    _buildSalesAndTopItemsSection(
                        constraints.maxWidth, context),
                    const SizedBox(height: 20),
                  ],
                ),
              ),
            ),
          ],
        );
      }),
    );
  }

  Widget _buildSectionTitle(String title) {
    return Text(
      title,
      style: f16BoldBlack,
    );
  }

  /// Grid of Order Metrics
  Widget _ordersMetricsGrid(double maxWidth) {
    return Obx(() {
      final counts = Get.find<AdminOrderController>().orderCounts.value;

      final items = [
        _MetricItem(
            title: AppStrings.pendingOrders,
            value: counts?.pending.toString() ?? "0",
            icon: Icons.receipt_long_rounded,
            color: const Color(0xFFF97316),
            onTap: () => _navigateToOrders(OrderStatus.pending)),
        _MetricItem(
            title: AppStrings.statusPreparing,
            value: counts?.preparing.toString() ?? "0",
            icon: Icons.outdoor_grill_rounded,
            color: const Color(0xFF3B82F6),
            onTap: () => _navigateToOrders(OrderStatus.preparing)),
        _MetricItem(
            title: AppStrings.readyToServe,
            value: counts?.ready.toString() ?? "0",
            icon: Icons.dinner_dining_rounded,
            color: const Color(0xFFA855F7),
            onTap: () => _navigateToOrders(OrderStatus.ready)),
        _MetricItem(
            title: AppStrings.statusDelivered,
            value: counts?.delivered.toString() ?? "0",
            icon: Icons.verified_rounded,
            color: const Color(0xFF22C55E),
            onTap: () => _navigateToOrders(OrderStatus.delivered)),
        _MetricItem(
            title: AppStrings.totalCompleted,
            value: counts?.completed.toString() ?? "0",
            icon: Icons.check_circle_outline_rounded,
            color: const Color(0xFF64748B),
            onTap: () => _navigateToOrders(OrderStatus.completed)),
      ];

      return _buildResponsiveGrid(items, maxWidth);
    });
  }

  /// Grid of Inventory Metrics
  Widget _inventoryMetricsGrid(double maxWidth) {
    return Obx(() {
      final data = controller.inventoryData.value;

      final items = [
        _MetricItem(
            title: AppStrings.categories,
            value: "${data?.totalCategories ?? 0}",
            icon: Icons.category_rounded,
            color: const Color(0xFFEC4899),
            onTap: () {
              controller.selectedScreen(HomeScreenType.categories);
              Get.offAll(() => const CategoriesScreen(),
                  binding: BindingsBuilder.put(() => CategoriesController()));
            }),
        _MetricItem(
            title: AppStrings.menuItems,
            value: "${data?.totalMenuItems ?? 0}",
            icon: Icons.restaurant_menu_rounded,
            color: const Color(0xFFEAB308),
            onTap: () {
              final menuController = Get.find<AppMenuController>();
              menuController.getMenuList();
              menuController.getCategoryList();
              controller.selectedScreen(HomeScreenType.menu);
              Get.offAll(() => const AdminMenuScreen(),
                  binding: BindingsBuilder.put(() => AppMenuController()));
            }),
        _MetricItem(
            title: AppStrings.activeTables,
            value: "${data?.totalTables ?? 0}",
            icon: Icons.table_bar_rounded,
            color: const Color(0xFF06B6D4),
            onTap: () {
              controller.selectedScreen(HomeScreenType.tables);
              Get.offAll(() => const TablesScreen(),
                  binding: BindingsBuilder.put(() => TablesController()));
            }),
      ];

      return _buildResponsiveGrid(items, maxWidth);
    });
  }

  Widget _buildResponsiveGrid(List<_MetricItem> items, double maxWidth) {
    double spacing = 12;
    double cardWidth;

    if (isDesktop) {
      int crossAxisCount = maxWidth > 1200 ? 5 : (maxWidth > 900 ? 4 : 3);
      cardWidth = (maxWidth -
              (isDesktop ? 40 : 32) -
              (spacing * (crossAxisCount - 1))) /
          crossAxisCount;
    } else {
      cardWidth = (maxWidth - 40 - spacing) / 2;
    }

    return Wrap(
      spacing: spacing,
      runSpacing: spacing,
      children: items
          .map((item) => _buildSummaryCard(
                item: item,
                width: cardWidth,
              ))
          .toList(),
    );
  }

  void _navigateToOrders(OrderStatus status) {
    final orderController = Get.find<AdminOrderController>();
    orderController.selectedStatus.value = status;
    orderController.fetchOrders();
    controller.selectedScreen(HomeScreenType.order);
    Get.offAll(
      () => const OrdersScreen(),
      binding: BindingsBuilder.put(() => AdminOrderController()),
    );
  }

  Widget _buildSummaryCard({
    required _MetricItem item,
    required double width,
  }) {
    return HoverWidget(
      onTap: item.onTap,
      builder: (isHovered) {
        return SizedBox(
          width: width,
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 200),
            constraints: const BoxConstraints(minHeight: 80),
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(10),
              border: Border.all(
                color: isHovered
                    ? item.color.withOpacity(0.5)
                    : Colors.grey.withOpacity(0.2),
                width: 1.5,
              ),
              boxShadow: [
                BoxShadow(
                  color: isHovered
                      ? item.color.withOpacity(0.05)
                      : const Color.fromRGBO(0, 0, 0, 0.01),
                  blurRadius: isHovered ? 8 : 2,
                  offset: const Offset(0, 2),
                ),
              ],
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Text(
                        item.title,
                        style: f14RegularGrey.copyWith(
                          color: AppColors.textSecondary,
                          fontWeight: FontWeight.w500,
                          fontSize: 13,
                        ),
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                      ),
                      const SizedBox(height: 4),
                      Text(
                        item.value,
                        style: f20BoldBlack.copyWith(fontSize: 22),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 8),
                Container(
                  width: 40,
                  height: 40,
                  decoration: BoxDecoration(
                    color: item.color.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Center(
                    child: Icon(item.icon, color: item.color, size: 20),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _buildSalesAndTopItemsSection(double maxWidth, BuildContext context) {
    if (isDesktop) {
      return Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(flex: 3, child: _buildTopSellingItemsCard()),
          horizontalSpace16,
          Expanded(flex: 3, child: _buildSalesTrendCard(context)),
        ],
      );
    } else {
      return Column(
        children: [
          _buildTopSellingItemsCard(),
          verticalSpace16,
          _buildSalesTrendCard(context),
        ],
      );
    }
  }

  Widget _buildSalesTrendCard(BuildContext context) {
    return Obx(() {
      final controller = Get.isRegistered<AnalyticsController>()
          ? Get.find<AnalyticsController>()
          : Get.put(AnalyticsController());

      final dashboardData = controller.dashboardResponse.value?.data;
      final summary = dashboardData?.summary;
      final breakdown = summary?.revenueBreakdown;

      double totalRevenue = (summary?.totalRevenue ?? 0).toDouble();
      int totalOrders = (summary?.totalOrders ?? 0).toInt();
      double avgOrderValue = (summary?.avgOrderValue ?? 0).toDouble();

      return Container(
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: Colors.grey.shade300, width: 1),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            const Text(AppStrings.salesSummary, style: f16BoldBlack),
            verticalSpace4,
            const Text(AppStrings.overviewOfPerformance, style: f12RegularGrey),
            verticalSpace20,
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                _buildSummaryMetric(AppStrings.totalRevenue,
                    "${AppStrings.rupeeSymbol}${totalRevenue.toStringAsFixed(2)}"),
                _buildSummaryMetric(AppStrings.totalOrders, "$totalOrders"),
                _buildSummaryMetric(AppStrings.avgOrderValue,
                    "${AppStrings.rupeeSymbol}${avgOrderValue.toStringAsFixed(2)}"),
              ],
            ),
            verticalSpace20,
            const Divider(height: 1),
            verticalSpace20,
            const Text(AppStrings.revenueBreakdown, style: f14BoldBlack),
            verticalSpace12,
            _buildBreakdownRow(AppStrings.subTotal, breakdown?.subTotal ?? 0),
            verticalSpace8,
            _buildBreakdownRow(
                AppStrings.appliedCharges, breakdown?.appliedCharges ?? 0),
            verticalSpace8,
            _buildBreakdownRow(AppStrings.discount, breakdown?.discount ?? 0,
                isDestructive: true),
          ],
        ),
      );
    });
  }

  Widget _buildSummaryMetric(String label, String value) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label, style: f12RegularGrey),
        const SizedBox(height: 4),
        Text(value, style: f16BoldBlack),
      ],
    );
  }

  Widget _buildBreakdownRow(String label, num amount,
      {bool isDestructive = false}) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(label,
            style: f14RegularGrey.copyWith(color: AppColors.textSecondary)),
        Text(
          "${AppStrings.rupeeSymbol}${amount.toStringAsFixed(2)}",
          style: f14BoldBlack.copyWith(
            color: isDestructive ? Colors.red : Colors.black,
          ),
        ),
      ],
    );
  }

  Widget _buildTopSellingItemsCard() {
    return Obx(() {
      final controller = Get.isRegistered<AnalyticsController>()
          ? Get.find<AnalyticsController>()
          : Get.put(AnalyticsController());
      final dashboardData = controller.dashboardResponse.value?.data;
      final topItems = dashboardData?.topItems ?? [];

      return Container(
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: Colors.grey.shade300, width: 1),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            const Text(AppStrings.topSellingItems, style: f16BoldBlack),
            verticalSpace4,
            const Text(AppStrings.bestPerformers, style: f12RegularGrey),
            verticalSpace20,
            if (topItems.isEmpty)
              SizedBox(
                height: 200,
                width: double.infinity,
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(Icons.eco_outlined,
                        size: 48, color: Colors.grey.withOpacity(0.3)),
                    verticalSpace12,
                    Text(AppStrings.noSalesData,
                        style: f14RegularGrey.copyWith(
                            color: AppColors.textSecondary)),
                  ],
                ),
              )
            else
              ListView.separated(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                itemCount: topItems.length > 5 ? 5 : topItems.length,
                separatorBuilder: (c, i) => const Divider(height: 24),
                itemBuilder: (context, index) {
                  final item = topItems[index];
                  return Row(
                    children: [
                      Container(
                        width: 40,
                        height: 40,
                        decoration: BoxDecoration(
                          color: AppColors.primary.withOpacity(0.1),
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: Center(
                            child: Text("#${index + 1}",
                                style: f14BoldBlack.copyWith(
                                    color: AppColors.primary))),
                      ),
                      horizontalSpace12,
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(item.itemName ?? AppStrings.unknown,
                                style: f14BoldBlack),
                            Text("${item.totalQuantity} ${AppStrings.sold}",
                                style: f12RegularGrey),
                          ],
                        ),
                      ),
                      Text(
                          "${AppStrings.rupeeSymbol}${(item.totalRevenue ?? 0).toStringAsFixed(0)}",
                          style: f14BoldBlack),
                    ],
                  );
                },
              ),
          ],
        ),
      );
    });
  }
}

class _MetricItem {
  final String title;
  final String value;
  final IconData icon;
  final Color color;
  final VoidCallback onTap;

  _MetricItem({
    required this.title,
    required this.value,
    required this.icon,
    required this.color,
    required this.onTap,
  });
}
