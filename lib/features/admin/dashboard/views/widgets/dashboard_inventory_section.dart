import 'package:vfoods/core/helpers/exports.dart';
import 'package:vfoods/features/admin/menu/menu_controller.dart';
import 'package:vfoods/features/admin/menu/views/admin_menu.dart';
import 'package:vfoods/features/admin/tables/controller/tables_controller.dart';
import 'package:vfoods/features/admin/tables/tables.dart';
import '../../../categories/views/categories.dart';
import 'dashboard_inventory_card.dart';

class DashboardInventorySection extends GetView<DashboardController> {
  final bool isDesktop;
  const DashboardInventorySection({super.key, required this.isDesktop});

  @override
  Widget build(BuildContext context) {
    return Obx(() {
      final data = controller.inventoryData.value;

      return LayoutBuilder(builder: (context, constraints) {
        double cardWidth = !isDesktop ? (constraints.maxWidth - 32) / 3 : 140;

        return Wrap(
          spacing: !isDesktop ? 12 : 16,
          runSpacing: 16,
          children: [
            DashboardInventoryCard(
              icon: Icons.category_outlined,
              count: "${data?.totalCategories ?? 0}",
              label: AppStrings.categories.tr,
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
            DashboardInventoryCard(
              icon: Icons.restaurant_menu,
              count: "${data?.totalMenuItems ?? 0}",
              label: AppStrings.menuItems.tr,
              width: cardWidth,
              borderColor: const Color(0xFF9C27B0),
              onTap: () {
                final menuController = Get.find<AppMenuController>();
                menuController.resetFilters();
                menuController.menuScreenInitialized = false;
                controller.selectedScreen(HomeScreenType.menu);
                Get.to(
                  () => const AdminMenuScreen(),
                  binding: BindingsBuilder.put(() => AppMenuController()),
                );
              },
            ),
            DashboardInventoryCard(
              icon: Icons.table_bar_outlined,
              count: "${data?.totalTables ?? 0}",
              label: AppStrings.tables.tr,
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
}
