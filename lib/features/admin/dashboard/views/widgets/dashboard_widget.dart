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
  final String bannerImageUrl =
      'https://encrypted-tbn0.gstatic.com/images?q=tbn:ANd9GcQBrsswSWK6sU0-Qczvehd0lz7Yoi_FBgU1HA&s';

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF8F9FA),
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (Helpers.isDesktop) const AdminHeaderWidget(showBackButton: false),
          Expanded(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(24),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Welcome header
                  _buildWelcomeHeader(),
                  const SizedBox(height: 40),

                  // Smart Order Overview
                  _buildSectionTitle("Smart Order Overview"),
                  const SizedBox(height: 20),
                  _ordersSection(),
                  const SizedBox(height: 40),

                  // Inventory Snapshot
                  _buildSectionTitle("Inventory Snapshot"),
                  const SizedBox(height: 20),
                  _inventorySection(),
                  const SizedBox(height: 40),

                  // Top Selling Items
                  _buildSectionTitle("Top Selling Items",
                      subtitle: "Best performers"),
                  const SizedBox(height: 20),
                  _popularItemsSection(),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildWelcomeHeader() {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              "Welcome, hardoi_kitchen",
              style: TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.w600,
                color: Colors.black87,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              "owner@hardoikitchen.com",
              style: TextStyle(
                fontSize: 13,
                color: Colors.grey.shade600,
              ),
            ),
          ],
        ),
        Row(
          children: [
            HoverWidget(
              builder: (isHovered) {
                return AnimatedContainer(
                  duration: const Duration(milliseconds: 200),
                  transform: isHovered
                      ? (Matrix4.identity()..scale(1.1))
                      : Matrix4.identity(),
                  padding: const EdgeInsets.all(10),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(color: Colors.grey.shade200),
                    boxShadow: isHovered
                        ? [
                            BoxShadow(
                              color: Colors.black.withOpacity(0.1),
                              blurRadius: 8,
                              offset: const Offset(0, 4),
                            )
                          ]
                        : [],
                  ),
                  child: Icon(Icons.notifications_outlined,
                      size: 20, color: Colors.grey.shade700),
                );
              },
            ),
            const SizedBox(width: 12),
            HoverWidget(
              builder: (isHovered) {
                return AnimatedContainer(
                  duration: const Duration(milliseconds: 200),
                  transform: isHovered
                      ? (Matrix4.identity()..scale(1.1))
                      : Matrix4.identity(),
                  width: 36,
                  height: 36,
                  decoration: BoxDecoration(
                    color: const Color(0xFF2C7A7B),
                    borderRadius: BorderRadius.circular(8),
                    boxShadow: isHovered
                        ? [
                            BoxShadow(
                              color: const Color(0xFF2C7A7B).withOpacity(0.4),
                              blurRadius: 8,
                              offset: const Offset(0, 4),
                            )
                          ]
                        : [],
                  ),
                  child: const Center(
                    child: Text(
                      "H",
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                );
              },
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildSectionTitle(String title, {String? subtitle}) {
    return Text(
      title,
      style: const TextStyle(
        fontSize: 16,
        fontWeight: FontWeight.w600,
        color: Colors.black87,
      ),
    );
  }

  Widget _ordersSection() {
    return Obx(() {
      final counts = Get.find<AdminOrderController>().orderCounts.value;

      return LayoutBuilder(builder: (context, constraints) {
        double cardWidth = Helpers.isMobile
            ? (constraints.maxWidth - 16) / 2
            : (constraints.maxWidth - 48) / 4;

        return Wrap(
          spacing: 16,
          runSpacing: 16,
          children: [
            _buildOrderCard(
              title: "New Orders Today",
              subtitle: "New Orders",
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
              title: "Orders in Kitchen",
              subtitle: "Order in Kitchen",
              count: counts?.pending.toString() ?? "0",
              gradient: const LinearGradient(
                colors: [Color(0xFFE67E50), Color(0xFFF39C6B)],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
              width: cardWidth,
              onTap: () {},
            ),
            _buildOrderCard(
              title: "Completed Orders",
              subtitle: "Completed List",
              count: counts?.delivered.toString() ?? "0",
              gradient: const LinearGradient(
                colors: [Color(0xFF8B7FC4), Color(0xFFA598D9)],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
              width: cardWidth,
              onTap: () {},
            ),
            _buildOrderCard(
              title: "Pending Orders",
              subtitle: "Pending List",
              count: "0",
              gradient: const LinearGradient(
                colors: [Color(0xFF4CAF50), Color(0xFF66BB6A)],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
              width: cardWidth,
              onTap: () {},
            ),
            _buildOrderCard(
              title: "Delivered Orders",
              subtitle: "Delivered List",
              count: counts?.delivered.toString() ?? "0",
              gradient: const LinearGradient(
                colors: [Color(0xFF42A5F5), Color(0xFF64B5F6)],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
              width: cardWidth,
              onTap: () {},
            ),
          ],
        );
      });
    });
  }

  Widget _buildOrderCard({
    required String title,
    required String subtitle,
    required String count,
    required LinearGradient gradient,
    required double width,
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
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(12),
            gradient: gradient,
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(isHovered ? 0.2 : 0.1),
                blurRadius: isHovered ? 12 : 8,
                offset: isHovered ? const Offset(0, 6) : const Offset(0, 4),
              ),
            ],
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Expanded(
                    child: Text(
                      title,
                      style: const TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w500,
                        color: Colors.white,
                      ),
                    ),
                  ),
                  Container(
                    padding: const EdgeInsets.all(6),
                    decoration: BoxDecoration(
                      color: Colors.white.withOpacity(0.2),
                      borderRadius: BorderRadius.circular(6),
                    ),
                    child: const Icon(
                      Icons.arrow_upward,
                      color: Colors.white,
                      size: 14,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              Text(
                count,
                style: const TextStyle(
                  fontSize: 32,
                  fontWeight: FontWeight.bold,
                  color: Colors.white,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                subtitle,
                style: TextStyle(
                  fontSize: 12,
                  color: Colors.white.withOpacity(0.9),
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
          spacing: 16,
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
          padding: const EdgeInsets.symmetric(vertical: 24, horizontal: 16),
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
              const SizedBox(height: 12),
              Text(
                count,
                style: const TextStyle(
                  fontSize: 28,
                  fontWeight: FontWeight.bold,
                  color: Colors.black87,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                label,
                style: TextStyle(
                  fontSize: 12,
                  color: Colors.grey.shade600,
                ),
                textAlign: TextAlign.center,
              ),
            ],
          ),
        );
      },
    );
  }

  /// 🔹 Popular Item Card
  Widget _popularItemCard({
    required String name,
    required String orders,
    required String bgImageUrl,
  }) {
    return HoverWidget(
      builder: (isHovered) {
        return AnimatedContainer(
          duration: const Duration(milliseconds: 200),
          transform: isHovered
              ? (Matrix4.identity()..scale(1.05))
              : Matrix4.identity(),
          width: 160,
          margin: const EdgeInsets.only(right: 16),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(16),
            image: DecorationImage(
              image: NetworkImage(bgImageUrl),
              fit: BoxFit.cover,
              colorFilter:
                  const ColorFilter.mode(AppColors.black38, BlendMode.darken),
            ),
            boxShadow: [
              BoxShadow(
                color: isHovered ? Colors.black26 : AppColors.black12,
                blurRadius: isHovered ? 12 : 6,
                offset: isHovered ? const Offset(0, 6) : const Offset(0, 0),
              )
            ],
          ),
          child: Padding(
            padding: const EdgeInsets.all(12),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.end,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(name,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: f16BoldWhite),
                verticalSpace4,
                Text(orders, style: f13BoldWhite),
              ],
            ),
          ),
        );
      },
    );
  }

  /// 🔥 Popular Items Section
  Widget _popularItemsSection() {
    return Obx(() {
      final menuData = analyticsController.menuAnalysisResponse.value?.data;
      final topItems = menuData?.topItems ?? [];

      if (topItems.isEmpty) {
        return Container(
          height: 200,
          padding: const EdgeInsets.all(32),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(16),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(0.05),
                blurRadius: 8,
                offset: const Offset(0, 2),
              ),
            ],
          ),
          child: Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(
                  Icons.restaurant_outlined,
                  size: 48,
                  color: Colors.grey.shade300,
                ),
                const SizedBox(height: 16),
                Text(
                  'No sales data yet',
                  style: TextStyle(
                    color: Colors.grey.shade600,
                    fontSize: 16,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ],
            ),
          ),
        );
      }

      // Take only top 5 items
      final displayItems = topItems.take(5).toList();

      return SizedBox(
        height: 120,
        child: ListView.builder(
          scrollDirection: Axis.horizontal,
          itemCount: displayItems.length,
          itemBuilder: (context, index) {
            final item = displayItems[index];
            final itemName = item.itemName ?? 'Unknown';
            final variant = item.variant ?? '';
            final displayName =
                variant.isNotEmpty ? '$itemName ($variant)' : itemName;
            final totalQuantity = item.totalQuantity ?? 0;
            final orders = '🔥 $totalQuantity sold';

            // Use a placeholder image or default
            final imageUrl = bannerImageUrl;

            return _popularItemCard(
              name: displayName,
              orders: orders,
              bgImageUrl: imageUrl,
            );
          },
        ),
      );
    });
  }
}
