import 'package:vfoods/core/helpers/exports.dart';
import 'package:vfoods/features/admin/orders/orders.dart';
import 'package:vfoods/features/admin/orders/controller/admin_order_controller.dart';
import 'dashboard_metric_card.dart';

class OrdersMetricsSection extends StatelessWidget {
  final double maxWidth;
  final bool isDesktop;

  const OrdersMetricsSection({
    super.key,
    required this.maxWidth,
    required this.isDesktop,
  });

  @override
  Widget build(BuildContext context) {
    return Obx(() {
      final counts = Get.find<AdminOrderController>().orderCounts.value;

      final items = [
        _MetricItem(
            title: AppStrings.pending.tr,
            value: counts?.pending.toString() ?? "0",
            icon: Icons.receipt_long_rounded,
            color: const Color(0xFFF97316),
            onTap: () => _navigateToOrders(OrderStatus.pending)),
        _MetricItem(
            title: AppStrings.preparing.tr,
            value: counts?.preparing.toString() ?? "0",
            icon: Icons.outdoor_grill_rounded,
            color: const Color(0xFF3B82F6),
            onTap: () => _navigateToOrders(OrderStatus.preparing)),
        _MetricItem(
            title: AppStrings.ready.tr,
            value: counts?.ready.toString() ?? "0",
            icon: Icons.dinner_dining_rounded,
            color: const Color(0xFFA855F7),
            onTap: () => _navigateToOrders(OrderStatus.ready)),
        _MetricItem(
            title: AppStrings.delivered.tr,
            value: counts?.delivered.toString() ?? "0",
            icon: Icons.verified_rounded,
            color: const Color(0xFF22C55E),
            onTap: () => _navigateToOrders(OrderStatus.delivered)),
        _MetricItem(
            title: AppStrings.completed.tr,
            value: counts?.completed.toString() ?? "0",
            icon: Icons.check_circle_outline_rounded,
            color: const Color(0xFF64748B),
            onTap: () => _navigateToOrders(OrderStatus.completed)),
        _MetricItem(
            title: AppStrings.cancelled.tr,
            value: counts?.cancelled.toString() ?? "0",
            icon: Icons.cancel_rounded,
            color: const Color(0xFF64748B),
            onTap: () => _navigateToOrders(OrderStatus.cancelled)),
      ];

      return _buildResponsiveGrid(items, maxWidth);
    });
  }

  void _navigateToOrders(OrderStatus status) {
    final orderController = Get.find<AdminOrderController>();
    orderController.selectedStatus.value = status;
    orderController.fetchOrders();

    if (Get.isRegistered<DashboardController>()) {
      Get.find<DashboardController>().selectedScreen(HomeScreenType.order);
    }

    Get.to(
      () => const OrdersScreen(),
      binding: BindingsBuilder.put(() => AdminOrderController()),
    );
  }

  Widget _buildResponsiveGrid(List<_MetricItem> items, double maxWidth) {
    double spacing = 12;
    double cardWidth;

    if (isDesktop) {
      // Desktop: Show all 6 cards in one row on large screens
      int crossAxisCount = maxWidth > 1000 ? 6 : (maxWidth > 800 ? 3 : 2);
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
          .map((item) => DashboardMetricCard(
                title: item.title,
                value: item.value,
                icon: item.icon,
                color: item.color,
                onTap: item.onTap,
                width: cardWidth,
              ))
          .toList(),
    );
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
