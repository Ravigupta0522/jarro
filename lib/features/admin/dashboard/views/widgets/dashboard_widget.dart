import 'package:vfoods/core/helpers/exports.dart';
import 'package:vfoods/features/admin/orders/admin_order_controller.dart';

class DashboardWidget extends GetView<DashboardController> {
  const DashboardWidget({super.key});

  @override
  Widget build(BuildContext context) {
    final isDesktop = Helpers.isDesktop;
    AdminOrderController orderController = Get.find<AdminOrderController>();

    return SizedBox(
      height: Helpers.height,
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(18),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            if (isDesktop) const AdminHeaderWidget(),
            verticalSpace20,
            // ---------------- Orders Section ----------------
            Obx(() {
              final counts = orderController.orderCounts.value;
              return Wrap(
                spacing: 20,
                runSpacing: 20,
                children: [
                  DashboardButton(
                    iconPath: Assets.svg.addOrder.path,
                    itemCount: counts?.ready.toString() ?? "0",
                    itemName: "New Orders",
                    onTap: () => SocketService.instance.connect(),
                  ),
                  DashboardButton(
                    iconPath: Assets.svg.clock.path,
                    itemCount: counts?.pending.toString() ?? "0",
                    itemName: "Pending Orders",
                    onTap: () {},
                  ),
                ],
              );
            }),
            verticalSpace30,

            // ---------------- Inventory Section ----------------
            Obx(() {
              final data = controller.inventoryData.value;
              if (controller.loading.value) {
                return const Center(child: CircularProgressIndicator());
              }
              if (data == null) return const Text('No Inventory Data');

              return Wrap(
                spacing: 20,
                runSpacing: 20,
                children: [
                  DashboardButton(
                    iconPath: Assets.svg.categories.path,
                    itemCount: "${data.totalCategories ?? 0}",
                    itemName: "Categories",
                    onTap: controller.fetchInventory,
                  ),
                  DashboardButton(
                    iconPath: Assets.svg.foodProducts.path,
                    itemCount: "${data.totalMenuItems ?? 0}",
                    itemName: "Menu Items",
                    onTap: controller.fetchInventory,
                  ),
                  DashboardButton(
                    iconPath: Assets.svg.tables.path,
                    itemCount: "${data.totalTables ?? 0}",
                    itemName: "Tables",
                    onTap: controller.fetchInventory,
                  ),
                ],
              );
            }),
          ],
        ),
      ),
    );
  }
}
