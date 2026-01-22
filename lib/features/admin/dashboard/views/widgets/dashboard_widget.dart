import 'package:vfoods/core/helpers/exports.dart';
import 'package:vfoods/features/admin/menu/menu_controller.dart';
import 'package:vfoods/features/admin/menu/views/admin_menu.dart';
import 'package:vfoods/features/admin/orders/orders.dart';
import 'package:vfoods/features/admin/tables/controller/tables_controller.dart';
import 'package:vfoods/features/admin/tables/tables.dart';
import '../../../analytics/controller/analytics_controller.dart';
import '../../../categories/views/categories.dart';
import '../../../orders/controller/admin_order_controller.dart';

class DashboardWidget extends GetView<DashboardController> {
  DashboardWidget({super.key});

  final AnalyticsController analyticsController =
      Get.put(AnalyticsController());

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.white,
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (Helpers.isDesktop) const AdminHeaderWidget(showBackButton: false),
          Expanded(
            child: SingleChildScrollView(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 15),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _ordersSection(),
                  Helpers.isDesktop ? verticalSpace15 : verticalSpace20,
                  _buildSectionTitle("Inventory Snapshot"),
                  Helpers.isDesktop ? verticalSpace10 : verticalSpace10,
                  _inventorySection(),
                  Helpers.isDesktop ? verticalSpace15 : verticalSpace20,
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSectionTitle(String title) {
    return Text(
      title,
      style: f18BoldBlack,
    );
  }

  Widget _ordersSection() {
    return Obx(() {
      final counts = Get.find<AdminOrderController>().orderCounts.value;

      return LayoutBuilder(builder: (context, constraints) {
        if (Helpers.isMobile) {
          double cardWidth = (constraints.maxWidth - 16) / 2;
          return Wrap(
            spacing: 16,
            runSpacing: 16,
            children: [
              _buildOrderCard(
                title: "Pending",
                subtitle: "In Kitchen",
                icon: Icons.reorder,
                count: counts?.pending.toString() ?? "0",
                gradient: const LinearGradient(
                  colors: [Color(0xFFE67E50), Color(0xFFF39C6B)],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
                width: cardWidth,
                onTap: () {
                  controller.selectedScreen(HomeScreenType.order);
                  Get.to(
                    () => const OrdersScreen(),
                    binding: BindingsBuilder.put(() => AdminOrderController()),
                  );
                },
              ),
              _buildOrderCard(
                title: "Preparing",
                subtitle: "Being Made",
                icon: Icons.restaurant,
                count: counts?.preparing.toString() ?? "0",
                gradient: const LinearGradient(
                  colors: [Color(0xFF4CAF50), Color(0xFF66BB6A)],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
                width: cardWidth,
                onTap: () {
                  controller.selectedScreen(HomeScreenType.order);
                  Get.to(
                    () => const OrdersScreen(),
                    binding: BindingsBuilder.put(() => AdminOrderController()),
                  );
                },
              ),
              _buildOrderCard(
                title: "Ready",
                subtitle: "To Serve",
                icon: Icons.check_circle_outline,
                count: counts?.ready.toString() ?? "0",
                gradient: const LinearGradient(
                  colors: [Color(0xFF3D4A5C), Color(0xFF4A5B7C)],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
                width: cardWidth,
                onTap: () {
                  controller.selectedScreen(HomeScreenType.order);
                  Get.to(
                    () => const OrdersScreen(),
                    binding: BindingsBuilder.put(() => AdminOrderController()),
                  );
                },
              ),
              _buildOrderCard(
                title: "Delivered",
                subtitle: "Completed",
                icon: Icons.check,
                count: counts?.delivered.toString() ?? "0",
                gradient: const LinearGradient(
                  colors: [Color(0xFF8B7FC4), Color(0xFFA598D9)],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
                width: cardWidth,
                onTap: () {
                  controller.selectedScreen(HomeScreenType.order);
                  Get.to(
                    () => const OrdersScreen(),
                    binding: BindingsBuilder.put(() => AdminOrderController()),
                  );
                },
              ),
              _buildOrderCard(
                title: "Complete",
                subtitle: "Completed",
                icon: Icons.check,
                count: counts?.completed.toString() ?? "0",
                gradient: const LinearGradient(
                  colors: [Color(0xFF8B7FC4), Color(0xFFA598D9)],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
                width: cardWidth,
                onTap: () {
                  controller.selectedScreen(HomeScreenType.order);
                  Get.to(
                    () => const OrdersScreen(),
                    binding: BindingsBuilder.put(() => AdminOrderController()),
                  );
                },
              ),
            ],
          );
        }

        // Desktop: Show as chain with arrows
        return SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              _buildOrderCard(
                title: "Pending",
                subtitle: "In Kitchen",
                icon: Icons.reorder,
                count: counts?.pending.toString() ?? "0",
                gradient: const LinearGradient(
                  colors: [Color(0xFFE67E50), Color(0xFFF39C6B)],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
                width: 180,
                onTap: () {
                  controller.selectedScreen(HomeScreenType.order);
                  Get.to(
                    () => const OrdersScreen(),
                    binding: BindingsBuilder.put(() => AdminOrderController()),
                  );
                },
              ),
              _buildArrow(),
              _buildOrderCard(
                title: "Preparing",
                subtitle: "Being Made",
                icon: Icons.restaurant,
                count: counts?.preparing.toString() ?? "0",
                gradient: const LinearGradient(
                  colors: [Color(0xFF4CAF50), Color(0xFF66BB6A)],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
                width: 180,
                onTap: () {
                  controller.selectedScreen(HomeScreenType.order);
                  Get.to(
                    () => const OrdersScreen(),
                    binding: BindingsBuilder.put(() => AdminOrderController()),
                  );
                },
              ),
              _buildArrow(),
              _buildOrderCard(
                title: "Ready",
                subtitle: "To Serve",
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
                onTap: () {
                  controller.selectedScreen(HomeScreenType.order);
                  Get.to(
                    () => const OrdersScreen(),
                    binding: BindingsBuilder.put(() => AdminOrderController()),
                  );
                },
              ),
              _buildArrow(),
              _buildOrderCard(
                title: "Delivered",
                subtitle: "Completed",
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
                onTap: () {
                  controller.selectedScreen(HomeScreenType.order);
                  Get.to(
                    () => const OrdersScreen(),
                    binding: BindingsBuilder.put(() => AdminOrderController()),
                  );
                },
              ),
              _buildArrow(),
              _buildOrderCard(
                title: "Complete",
                subtitle: "Completed",
                icon: Icons.check,
                count: counts?.completed.toString() ?? "0",
                gradient: const LinearGradient(
                  colors: [Color(0xFF8B7FC4), Color(0xFFA598D9)],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
                width: 180,
                onTap: () {
                  controller.selectedScreen(HomeScreenType.order);
                  Get.to(
                    () => const OrdersScreen(),
                    binding: BindingsBuilder.put(() => AdminOrderController()),
                  );
                },
              ),
            ],
          ),
        );
      });
    });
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

  Widget _buildOrderCard({
    required String title,
    required String subtitle,
    required String count,
    required LinearGradient gradient,
    required double width,
    required VoidCallback onTap,
    IconData? icon,
  }) {
    // Extract primary color from gradient
    final primaryColor = gradient.colors.first;

    return HoverWidget(
      onTap: onTap,
      builder: (isHovered) {
        return AnimatedContainer(
          duration: const Duration(milliseconds: 200),
          transform: isHovered
              ? (Matrix4.identity()..scale(1.02))
              : Matrix4.identity(),
          width: width,
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(
            color: AppColors.white,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(
              color: primaryColor.withOpacity(0.3),
              width: 1.5,
            ),
            boxShadow: [
              BoxShadow(
                color: isHovered
                    ? primaryColor.withOpacity(0.25)
                    : Colors.black.withOpacity(0.05),
                blurRadius: isHovered ? 12 : 8,
                offset: const Offset(0, 2),
              ),
            ],
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              // Icon on left
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: primaryColor.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Icon(
                  icon ?? Icons.shopping_bag,
                  color: primaryColor,
                  size: 28,
                ),
              ),
              horizontalSpace16,
              // Text content on right
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      style: f14SemiboldBlack.copyWith(
                        color: Colors.grey.shade700,
                      ),
                    ),
                    verticalSpace4,
                    Text(count, style: f20BoldBlack),
                  ],
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  /// 🔹 Inventory Section
  Widget _inventorySection() {
    return Obx(() {
      final data = controller.inventoryData.value;

      return LayoutBuilder(builder: (context, constraints) {
        double cardWidth =
            Helpers.isMobile ? (constraints.maxWidth - 32) / 3 : 140;

        return Wrap(
          spacing: Helpers.isMobile ? 12 : 16,
          runSpacing: 16,
          children: [
            _buildInventoryCard(
              icon: Icons.category_outlined,
              count: "${data?.totalCategories ?? 0}",
              label: "Categories",
              width: cardWidth,
              borderColor: const Color(0xFFFF9800),
              onTap: () {
                controller.selectedScreen(HomeScreenType.categories);
                Get.to(
                  () => const CategoriesScreen(),
                  binding: BindingsBuilder.put(() => CategoriesController()),
                );
              },
            ),
            _buildInventoryCard(
              icon: Icons.restaurant_menu,
              count: "${data?.totalMenuItems ?? 0}",
              label: "Menu Items",
              width: cardWidth,
              borderColor: const Color(0xFF9C27B0),
              onTap: () {
                controller.selectedScreen(HomeScreenType.menu);
                Get.to(
                  () => const AdminMenuScreen(),
                  binding: BindingsBuilder.put(() => AppMenuController()),
                );
              },
            ),
            _buildInventoryCard(
              icon: Icons.table_bar_outlined,
              count: "${data?.totalTables ?? 0}",
              label: "Tables",
              width: cardWidth,
              borderColor: const Color(0xFF2196F3),
              onTap: () {
                controller.selectedScreen(HomeScreenType.tables);
                Get.to(
                  () => const TablesScreen(),
                  binding: BindingsBuilder.put(() => TablesController()),
                );
              },
            ),
          ],
        );
      });
    });
  }

  Widget _buildInventoryCard({
    required IconData icon,
    required String count,
    required String label,
    required double width,
    required Color borderColor,
    required VoidCallback onTap,
  }) {
    return HoverWidget(
      onTap: onTap,
      builder: (isHovered) {
        return AnimatedContainer(
          duration: const Duration(milliseconds: 200),
          transform: isHovered
              ? (Matrix4.identity()..scale(1.02))
              : Matrix4.identity(),
          width: width,
          padding: const EdgeInsets.symmetric(vertical: 20, horizontal: 16),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: borderColor, width: 2),
            boxShadow: isHovered
                ? [
                    BoxShadow(
                      color: borderColor.withOpacity(0.2),
                      blurRadius: 12,
                      offset: const Offset(0, 4),
                    )
                  ]
                : [],
          ),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(
                icon,
                size: 32,
                color: Colors.grey.shade700,
              ),
              verticalSpace10,
              Text(count, style: f20BoldBlack),
              verticalSpace4,
              Text(
                label,
                style: f12RegularGrey,
                textAlign: TextAlign.center,
              ),
            ],
          ),
        );
      },
    );
  }
}
