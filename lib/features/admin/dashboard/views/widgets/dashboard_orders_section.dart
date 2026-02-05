import 'package:vfoods/core/helpers/exports.dart';
import 'package:vfoods/features/admin/orders/controller/admin_order_controller.dart';
import 'package:vfoods/features/admin/orders/orders.dart';
import '../../../dashboard/controller/dashboard_controller.dart';
import 'dashboard_order_card.dart';

class DashboardOrdersSection extends GetView<DashboardController> {
  final bool isDesktop;
  const DashboardOrdersSection({super.key, required this.isDesktop});

  @override
  Widget build(BuildContext context) {
    return Obx(() {
      // Ensure current controller's orderCounts is accessed safely
      // We essentially need the order counts. If the logic is in AdminOrderController, retrieve it from there.
      // Based on previous file, it was accessing AdminOrderController directly.
      final counts = Get.find<AdminOrderController>().orderCounts.value;

      return LayoutBuilder(builder: (context, constraints) {
        if (!isDesktop) {
          double cardWidth = (constraints.maxWidth - 16) / 2;
          return Wrap(
            spacing: 16,
            runSpacing: 16,
            children: [
              _buildCard(
                title: AppStrings.pending,
                subtitle: AppStrings.inKitchen,
                icon: Icons.reorder,
                count: counts?.pending.toString() ?? "0",
                gradient: const LinearGradient(
                  colors: [Color(0xFFE67E50), Color(0xFFF39C6B)],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
                width: cardWidth,
                status: OrderStatus.pending,
              ),
              _buildCard(
                title: AppStrings.preparing,
                subtitle: AppStrings.beingMade,
                icon: Icons.restaurant,
                count: counts?.preparing.toString() ?? "0",
                gradient: const LinearGradient(
                  colors: [Color(0xFF4CAF50), Color(0xFF66BB6A)],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
                width: cardWidth,
                status: OrderStatus.preparing,
              ),
              _buildCard(
                title: AppStrings.ready,
                subtitle: AppStrings.toServe,
                icon: Icons.check_circle_outline,
                count: counts?.ready.toString() ?? "0",
                gradient: const LinearGradient(
                  colors: [Color(0xFF3D4A5C), Color(0xFF4A5B7C)],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
                width: cardWidth,
                status: OrderStatus.ready,
              ),
              _buildCard(
                title: AppStrings.delivered,
                subtitle: AppStrings.completed,
                icon: Icons.check,
                count: counts?.delivered.toString() ?? "0",
                gradient: const LinearGradient(
                  colors: [Color(0xFF8B7FC4), Color(0xFFA598D9)],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
                width: cardWidth,
                status: OrderStatus.delivered,
              ),
              _buildCard(
                title: AppStrings.complete,
                subtitle: AppStrings.completed,
                icon: Icons.check,
                count: counts?.completed.toString() ?? "0",
                gradient: const LinearGradient(
                  colors: [Color(0xFF8B7FC4), Color(0xFFA598D9)],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
                width: cardWidth,
                status: OrderStatus.completed,
              ),
            ],
          );
        }

        // Desktop: Show as chain with arrows
        return Container(
          width: double.infinity,
          child: Wrap(
            alignment: WrapAlignment.start,
            crossAxisAlignment: WrapCrossAlignment.center,
            runSpacing: 16,
            children: [
              _buildCard(
                title: AppStrings.pending,
                subtitle: AppStrings.inKitchen,
                icon: Icons.reorder,
                count: counts?.pending.toString() ?? "0",
                gradient: const LinearGradient(
                  colors: [Color(0xFFE67E50), Color(0xFFF39C6B)],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
                width: 180,
                status: OrderStatus.pending,
              ),
              _buildArrow(),
              _buildCard(
                title: AppStrings.preparing,
                subtitle: AppStrings.beingMade,
                icon: Icons.restaurant,
                count: counts?.preparing.toString() ?? "0",
                gradient: const LinearGradient(
                  colors: [Color(0xFF4CAF50), Color(0xFF66BB6A)],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
                width: 180,
                status: OrderStatus.preparing,
              ),
              _buildArrow(),
              _buildCard(
                title: AppStrings.ready,
                subtitle: AppStrings.toServe,
                icon: Icons.local_dining_outlined,
                count: counts?.ready.toString() ?? "0",
                gradient: const LinearGradient(
                  colors: [
                    Color.fromARGB(255, 215, 89, 226),
                    Color.fromARGB(255, 228, 87, 192)
                  ],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
                width: 180,
                status: OrderStatus.ready,
              ),
              _buildArrow(),
              _buildCard(
                title: AppStrings.delivered,
                subtitle: AppStrings.completed,
                icon: Icons.delivery_dining,
                count: counts?.delivered.toString() ?? "0",
                gradient: const LinearGradient(
                  colors: [
                    Color.fromARGB(255, 243, 157, 28),
                    Color.fromARGB(255, 245, 160, 32)
                  ],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
                width: 180,
                status: OrderStatus.delivered,
              ),
              _buildArrow(),
              _buildCard(
                title: AppStrings.complete,
                subtitle: AppStrings.completed,
                icon: Icons.check,
                count: counts?.completed.toString() ?? "0",
                gradient: const LinearGradient(
                  colors: [Color(0xFF8B7FC4), Color(0xFFA598D9)],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
                width: 180,
                status: OrderStatus.completed,
              ),
            ],
          ),
        );
      });
    });
  }

  Widget _buildCard({
    required String title,
    required String subtitle,
    required String count,
    required LinearGradient gradient,
    required double width,
    required OrderStatus status,
    IconData? icon,
  }) {
    return DashboardOrderCard(
      title: title,
      subtitle: subtitle,
      count: count,
      gradient: gradient,
      width: width,
      icon: icon,
      onTap: () {
        final orderController = Get.find<AdminOrderController>();
        orderController.selectedStatus.value = status;
        orderController.fetchOrders();
        controller.selectedScreen(HomeScreenType.order);
        Get.offAll(
          () => const OrdersScreen(),
          binding: BindingsBuilder.put(() => AdminOrderController()),
        );
      },
    );
  }

  Widget _buildArrow() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 8),
      child: Icon(
        Icons.arrow_forward,
        color: Colors.grey.shade400,
        size: 28,
      ),
    );
  }
}
