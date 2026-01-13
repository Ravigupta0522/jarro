import 'package:vfoods/core/helpers/exports.dart';
import 'package:vfoods/core/services/tts_notification_service.dart';
import 'package:vfoods/features/admin/dashboard/views/widgets/dashboard_button.dart';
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
      backgroundColor: AppColors.white,
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (Helpers.isDesktop) const AdminHeaderWidget(showBackButton: false),
          Expanded(
            child: SingleChildScrollView(
              padding: const EdgeInsets.symmetric(
                horizontal: 24,
                vertical: 10,
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // 🧪 TEST BUTTONS - Remove after testing
                  // paymentSoundTesting(),

                  verticalSpace15,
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
                  _popularItemsSection(),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Container paymentSoundTesting() {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.orange.shade50,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.orange.shade200),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            "🧪 TTS Test Buttons (Remove after testing)",
            style: f14BoldBlack.copyWith(color: Colors.orange.shade900),
          ),
          verticalSpace10,
          Row(
            children: [
              Expanded(
                child: ElevatedButton.icon(
                  onPressed: () {
                    try {
                      Get.find<TtsNotificationService>()
                          .announceNewOrder(tableNumber: "5");
                    } catch (e) {
                      Helpers.showSnackBar("TTS Error: $e");
                    }
                  },
                  icon: const Icon(Icons.shopping_bag),
                  label: const Text("Test Order Sound"),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.orange,
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(vertical: 12),
                  ),
                ),
              ),
              horizontalSpace10,
              Expanded(
                child: ElevatedButton.icon(
                  onPressed: () {
                    try {
                      Get.find<TtsNotificationService>().announceNewPayment(
                        tableNumber: "7",
                      );
                    } catch (e) {
                      Helpers.showSnackBar("TTS Error: $e");
                    }
                  },
                  icon: const Icon(Icons.payment),
                  label: const Text("Test Payment Sound"),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.blue,
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(vertical: 12),
                  ),
                ),
              ),
            ],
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
        return Wrap(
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
        );
      });
    });
  }

  /// 🔹 Inventory Section
  Widget _inventorySection() {
    return Obx(() {
      final data = controller.inventoryData.value;

      return LayoutBuilder(builder: (context, constraints) {
        return Wrap(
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
                  () => const AdminMenuScreen(),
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
          ],
        );
      });
    });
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

  /// 🔥 Popular Items Section
  Widget _popularItemsSection() {
    return Obx(() {
      final menuData = analyticsController.menuAnalysisResponse.value?.data;
      final topItems = menuData?.topItems ?? [];

      if (topItems.isEmpty) {
        return Container(
          height: 120,
          decoration: BoxDecoration(
            color: Colors.grey.shade100,
            borderRadius: BorderRadius.circular(12),
          ),
          child: Center(
            child: Text(
              'No popular items yet',
              style: TextStyle(
                color: Colors.grey.shade500,
                fontSize: 14,
              ),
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
