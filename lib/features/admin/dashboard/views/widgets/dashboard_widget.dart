import 'package:vfoods/core/helpers/exports.dart';
import 'package:vfoods/features/admin/dashboard/views/widgets/dashboard_button.dart';
import 'package:vfoods/features/admin/menu/menu_controller.dart';
import 'package:vfoods/features/admin/menu/views/admin_menu.dart';
import 'package:vfoods/features/admin/orders/views/widgets/admin_orders_widgets.dart';
import 'package:vfoods/features/admin/tables/views/admin_tables.dart';

import '../../../analytics/analytics_controller.dart';
import '../../../categories/views/categories.dart';
import '../../../orders/admin_order_controller.dart';
import '../../../tables/admin_tables_controller.dart';

class DashboardWidget extends GetView<DashboardController> {
  DashboardWidget({super.key});

  final AnalyticsController analyticsController =
      Get.put(AnalyticsController());
  final String bannerImageUrl =
      'https://encrypted-tbn0.gstatic.com/images?q=tbn:ANd9GcQBrsswSWK6sU0-Qczvehd0lz7Yoi_FBgU1HA&s';

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.white,
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (Helpers.isDesktop) const AdminHeaderWidget(),
          Expanded(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(18),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _sectionTitle("Orders"),
                  verticalSpace15,
                  _ordersSection(),
                  verticalSpace30,
                  _sectionTitle("📦 Inventory"),
                  verticalSpace12,
                  _inventorySection(),
                  verticalSpace15,
                  verticalSpace30,
                  _sectionTitle("🔥 Popular This Month"),
                  verticalSpace12,
                  _popularSection(),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  /// 🔹 Section Title
  Widget _sectionTitle(String title) {
    return Text(title, style: f18BoldBlack);
  }

  /// 🔹 Orders Section
  Widget _ordersSection() {
    return Obx(() {
      final counts = Get.find<AdminOrderController>().orderCounts.value;

      return LayoutBuilder(builder: (context, constraints) {
        double maxWidth = constraints.maxWidth;

        if (maxWidth < 800) {}
        if (maxWidth < 500) {}

        return Wrap(
          spacing: 16,
          runSpacing: 16,
          children: [
            DashboardButton(
              iconPath: Assets.svg.addOrder.path,
              itemCount: counts?.ready.toString() ?? "0",
              itemName: "New Orders",
              onTap: () {
                controller.selectedScreen(HomeScreenType.order);
                Get.to(
                  () => const AdminOrdersScreen(),
                  binding: BindingsBuilder.put(() => AdminOrderController()),
                );
              },
            ),
            DashboardButton(
              iconPath: Assets.svg.addOrder.path,
              itemCount: counts?.pending.toString() ?? "0",
              itemName: "Pending Orders",
              onTap: () {},
            ),
            DashboardButton(
              iconPath: Assets.svg.addOrder.path,
              itemCount: counts?.delivered.toString() ?? "0",
              itemName: "Delivered Orders",
              onTap: () {},
            ),
          ],
        );
      });
    });
  }

  Widget _inventorySection() {
    return Obx(() {
      final data = controller.inventoryData.value;

      if (controller.loading.value) {
        return const Center(child: CircularProgressIndicator());
      }
      if (data == null) return const Text("No Inventory Data");

      return LayoutBuilder(builder: (context, constraints) {
        return Wrap(
          spacing: 16,
          runSpacing: 16,
          children: [
            DashboardButton(
              iconPath: Assets.svg.categories.path,
              itemCount: "${data.totalCategories ?? 0}",
              itemName: "Categories",
              onTap: () {
                controller.selectedScreen(HomeScreenType.categories);
                Get.to(
                  () => const CategoriesScreen(),
                  binding: BindingsBuilder.put(() => CategoriesController()),
                );
              },
            ),
            DashboardButton(
              iconPath: Assets.svg.foodProducts.path,
              itemCount: "${data.totalMenuItems ?? 0}",
              itemName: "Menu Items",
              onTap: () {
                controller.selectedScreen(HomeScreenType.menu);
                Get.to(
                  () => const AdminMenuScreen(),
                  binding: BindingsBuilder.put(() => AppMenuController()),
                );
              },
            ),
            DashboardButton(
              iconPath: Assets.svg.tables.path,
              itemCount: "${data.totalTables ?? 0}",
              itemName: "Tables",
              onTap: () {
                controller.selectedScreen(HomeScreenType.tables);
                Get.to(
                  () => const AdminTablesScreen(),
                  binding: BindingsBuilder.put(() => AdminTablesController()),
                );
              },
            ),
          ],
        );
      });
    });
  }

  /// 🔹 Popular Items Section
  Widget _popularSection() {
    return SizedBox(
      height: 200,
      child: Obx(() {
        final analyticsController = Get.find<AnalyticsController>();

        if (analyticsController.invoicesResponse.value == null) {
          return const Center(child: CircularProgressIndicator());
        }

        final topItems = analyticsController.getMostOrderedItems(top: 5);

        if (topItems.isEmpty) {
          return const Center(child: Text("No popular items yet"));
        }

        return ListView.builder(
          scrollDirection: Axis.horizontal,
          itemCount: topItems.length,
          itemBuilder: (context, index) {
            final item = topItems[index];
            return _popularItemCard(
              name: item["name"],
              orders: "${item["orders"]} orders",
              bgImageUrl: bannerImageUrl,
            );
          },
        );
      }),
    );
  }

  /// 🔹 Popular Item Card
  Widget _popularItemCard({
    required String name,
    required String orders,
    required String bgImageUrl,
  }) {
    return Container(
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
        boxShadow: const [BoxShadow(color: AppColors.black12, blurRadius: 6)],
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
  }
}
