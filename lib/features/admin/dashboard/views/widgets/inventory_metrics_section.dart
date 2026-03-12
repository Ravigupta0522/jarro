import 'package:vfoods/core/helpers/exports.dart';
import 'package:vfoods/features/admin/menu/menu_controller.dart';
import 'package:vfoods/features/admin/menu/views/admin_menu.dart';
import 'package:vfoods/features/admin/tables/controller/tables_controller.dart';
import 'package:vfoods/features/admin/tables/tables.dart';
import 'package:vfoods/features/admin/categories/views/categories.dart';
import 'dashboard_metric_card.dart';

class InventoryMetricsSection extends StatelessWidget {
  final double maxWidth;
  final bool isDesktop;

  const InventoryMetricsSection({
    super.key,
    required this.maxWidth,
    required this.isDesktop,
  });

  @override
  Widget build(BuildContext context) {
    return Obx(() {
      // We can use Get.find<DashboardController>()
      final controller = Get.find<DashboardController>();
      final data = controller.inventoryData.value;

      final items = [
        _MetricItem(
            title: AppStrings.categories.tr,
            value: "${data?.totalCategories ?? 0}",
            icon: Icons.category_rounded,
            color: const Color(0xFFEC4899),
            onTap: () {
              controller.selectedScreen(HomeScreenType.categories);
              Get.to(() => const CategoriesScreen(),
                  binding: BindingsBuilder.put(() => CategoriesController()));
            }),
        _MetricItem(
            title: AppStrings.menu.tr,
            value: "${data?.totalMenuItems ?? 0}",
            icon: Icons.restaurant_menu_rounded,
            color: const Color(0xFFEAB308),
            onTap: () {
              final menuController = Get.find<AppMenuController>();
              menuController.resetFilters();
              menuController.menuScreenInitialized = false;
              controller.selectedScreen(HomeScreenType.menu);
              Get.to(() => const AdminMenuScreen(),
                  binding: BindingsBuilder.put(() => AppMenuController()));
            }),
        _MetricItem(
            title: AppStrings.tables.tr,
            value: "${data?.totalTables ?? 0}",
            icon: Icons.table_bar_rounded,
            color: const Color(0xFF06B6D4),
            onTap: () {
              controller.selectedScreen(HomeScreenType.tables);
              Get.to(() => const TablesScreen(),
                  binding: BindingsBuilder.put(() => TablesController()));
            }),
      ];

      return _buildResponsiveGrid(items, maxWidth);
    });
  }

  Widget _buildResponsiveGrid(List<_MetricItem> items, double maxWidth) {
    double spacing = 12;
    double cardWidth;

    if (isDesktop) {
      int crossAxisCount = maxWidth > 1200 ? 5 : (maxWidth > 900 ? 4 : 3);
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
