import 'package:vfoods/core/helpers/exports.dart';
import 'package:vfoods/features/admin/dashboard/views/widgets/dashboard_button.dart';
import 'package:vfoods/features/admin/manual_bill/controller/manual_bill_controller.dart';
import 'package:vfoods/features/admin/manual_bill/manual_bill.dart';
import 'package:vfoods/features/admin/menu/menu_controller.dart';
import 'package:vfoods/features/admin/menu/views/menu.dart';
import 'package:vfoods/features/admin/orders/views/orders.dart';
import 'package:vfoods/features/admin/tables/controller/tables_controller.dart';
import '../../../analytics/analytics_controller.dart';
import '../../../categories/views/categories.dart';
import '../../../orders/admin_order_controller.dart';

import '../../../tables/views/tables.dart';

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
              padding: const EdgeInsets.symmetric(
                horizontal: 24,
                vertical: 10,
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  titleText("📦 Orders Status"),
                  verticalSpace5,
                  _ordersSection(),
                  verticalSpace15,
                  titleText("📦 Inventory"),
                  verticalSpace5,
                  _inventorySection(),
                  verticalSpace15,
                  titleText("🔥 Popular This Month"),
                  verticalSpace5,
                  _popularSection(),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget titleText(String title) {
    return Text(title, style: f18BoldBlack);
  }

  Widget _ordersSection() {
    return Obx(() {
      final counts = Get.find<AdminOrderController>().orderCounts.value;

      return LayoutBuilder(builder: (context, constraints) {
        return AnimatedShimmer(
          isLoading: controller.loading.value,
          child: Wrap(
            spacing: 16,
            runSpacing: 16,
            children: [
              DashboardButton(
                width: Helpers.isMobile ? (constraints.maxWidth - 16) / 2 : 200,
                iconPath: Assets.svg.newOrder.path,
                itemCount: counts?.ready.toString() ?? "0",
                itemName: AppStrings.newOrder,
                onTap: () {
                  controller.selectedScreen(HomeScreenType.order);
                  Get.to(
                    () => const OrdersScreen(),
                    binding: BindingsBuilder.put(() => AdminOrderController()),
                  );
                },
              ),
              DashboardButton(
                width: Helpers.isMobile ? (constraints.maxWidth - 16) / 2 : 200,
                iconPath: Assets.svg.addOrder.path,
                itemCount: counts?.pending.toString() ?? "0",
                itemName: AppStrings.pendingOrders,
                onTap: () {},
              ),
              DashboardButton(
                width: Helpers.isMobile ? (constraints.maxWidth - 16) / 2 : 200,
                iconPath: Assets.svg.delivered.path,
                itemCount: counts?.delivered.toString() ?? "0",
                itemName: AppStrings.deliveredOrders,
                onTap: () {},
              ),
            ],
          ),
        );
      });
    });
  }

  /// 🔹 Inventory Section
  Widget _inventorySection() {
    return Obx(() {
      final data = controller.inventoryData.value;

      return LayoutBuilder(builder: (context, constraints) {
        return AnimatedShimmer(
          isLoading: controller.loading.value,
          index: 1,
          child: Wrap(
            spacing: 16,
            runSpacing: 16,
            children: [
              DashboardButton(
                width: Helpers.isMobile ? (constraints.maxWidth - 16) / 2 : 200,
                iconPath: Assets.svg.categories.path,
                itemCount: "${data?.totalCategories ?? 0}",
                itemName: AppStrings.categories,
                onTap: () {
                  controller.selectedScreen(HomeScreenType.categories);
                  Get.to(
                    () => const CategoriesScreen(),
                    binding: BindingsBuilder.put(() => CategoriesController()),
                  );
                },
              ),
              DashboardButton(
                width: Helpers.isMobile ? (constraints.maxWidth - 16) / 2 : 200,
                iconPath: Assets.svg.foodProducts.path,
                itemCount: "${data?.totalMenuItems ?? 0}",
                itemName: AppStrings.menuItems,
                onTap: () {
                  controller.selectedScreen(HomeScreenType.menu);
                  Get.to(
                    () => const MenuScreen(),
                    binding: BindingsBuilder.put(() => AppMenuController()),
                  );
                },
              ),
              DashboardButton(
                width: Helpers.isMobile ? (constraints.maxWidth - 16) / 2 : 200,
                iconPath: Assets.svg.tables.path,
                itemCount: "${data?.totalTables ?? 0}",
                itemName: AppStrings.tables,
                onTap: () {
                  controller.selectedScreen(HomeScreenType.tables);
                  Get.to(
                    () => const TablesScreen(),
                    binding: BindingsBuilder.put(() => TablesController()),
                  );
                },
              ),
              ElevatedButton(
                  onPressed: () {
                    Get.to(
                      () => const ManualBilling(),
                      binding:
                          BindingsBuilder.put(() => ManualBillController()),
                    );
                  },
                  child: Text("cheak ")),
            ],
          ),
        );
      });
    });
  }

  /// 🔹 Popular Items Section
  Widget _popularSection() {
    return SizedBox(
      height: 200,
      child: Obx(() {
        final topItems = analyticsController.getMostOrderedItems(top: 5);

        return ListView.builder(
          scrollDirection: Axis.horizontal,
          itemCount: topItems.isEmpty ? 3 : topItems.length,
          itemBuilder: (context, index) {
            if (controller.loading.value || topItems.isEmpty) {
              // shimmer card placeholder
              return AnimatedShimmer(
                isLoading: true,
                index: index,
                child: _popularItemCard(
                  name: "Loading...",
                  orders: "",
                  bgImageUrl: bannerImageUrl,
                ),
              );
            }

            final item = topItems[index];
            return AnimatedShimmer(
              isLoading: false,
              index: index,
              child: _popularItemCard(
                name: item["name"],
                orders: "${item["orders"]} orders",
                // bgImageUrl: bannerImageUrl,
                bgImageUrl: item["image"] ?? bannerImageUrl,
              ),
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
