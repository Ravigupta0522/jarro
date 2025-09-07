import 'package:vfoods/core/helpers/exports.dart';
import 'package:vfoods/features/admin/inventory/inventory_controller.dart';

class InventoryWidget extends GetView<InventoryController> {
  const InventoryWidget({super.key});

  @override
  Widget build(BuildContext context) {
    return ListView(
      children: [
        Column(
          mainAxisAlignment: MainAxisAlignment.start,
          children: [
            if (Helpers.isDesktop) const AdminHeaderWidget(),
            Obx(() {
              if (controller.loading.value) {
                return const CircularProgressIndicator();
              }

              final data = controller.inventoryData.value;

              if (data == null) {
                return const Text('No data available');
              }

              return menuButtons(
                totalCategories: data.totalCategories ?? 0,
                totalItems: data.totalMenuItems ?? 0,
                totalTables: data.totalTables ?? 0,
              );
            }),
          ],
        ),
      ],
    );
  }

  Wrap menuButtons({
    required int totalCategories,
    required int totalItems,
    required int totalTables,
  }) {
    return Wrap(
      spacing: 20,
      runSpacing: 20,
      alignment: WrapAlignment.start,
      children: [
        DashboardButton(
          iconPath: Assets.svg.categories.path,
          itemCount: "$totalCategories",
          itemName: AppStrings.categories,
          onTap: controller.onCategoryTapped,
        ),
        DashboardButton(
          iconPath: Assets.svg.foodProducts.path,
          itemCount: "$totalItems",
          itemName: AppStrings.menu,
          onTap: controller.onMenuTapped,
        ),
        DashboardButton(
          iconPath: Assets.svg.tables.path,
          itemCount: "$totalTables",
          itemName: AppStrings.tables,
          onTap: controller.onTableTapped,
        ),
      ],
    );
  }
}
