import 'package:vfoods/core/helpers/exports.dart';
import 'package:vfoods/features/admin/tables/controller/tables_controller.dart';
import 'package:vfoods/features/admin/settings/controller/admin_profile_controller.dart';
import 'package:vfoods/features/admin/tables/widgets/add_table.dart';

import 'table_card_widget.dart';

class TablesWidget extends GetView<TablesController> {
  const TablesWidget({super.key});

  @override
  Widget build(BuildContext context) {
    Get.put(AdminProfileController());
    return Scaffold(
      backgroundColor: AppColors.white,
      body: LayoutBuilder(builder: (context, constraints) {
        return Column(
          children: [
            Helpers.isDesktop
                ? const AdminHeaderWidget(showBackButton: false)
                : const SizedBox.shrink(),
            Expanded(
              child: Obx(() {
                if (controller.loading.value) {
                  return const Center(child: CircularProgressIndicator());
                }
                return SingleChildScrollView(
                  child: Column(
                    children: [
                      // Search + Add button
                      Padding(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 15.0, vertical: 12),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Expanded(
                              child: AppTextField(
                                textEditingController:
                                    controller.searchTableCtrl,
                                hintText: AppStrings.searchTable.tr,
                                hintStyle: f12BoldGrey,
                                onTextChanged: controller.onSearch,
                              ),
                            ),
                            horizontalSpace10,
                            ActionButtonWidget(
                              onPressed: () {
                                Get.to(() => const AddTableScreen());
                              },
                              buttonText: AppStrings.addTable.tr,
                            ),
                          ],
                        ),
                      ),

                      // Table list
                      _buildTableList(),
                    ],
                  ),
                );
              }),
            ),
          ],
        );
      }),
    );
  }

  Widget _buildTableList() {
    return Obx(() {
      // Loading is now handled in the parent widget
      if (controller.filteredTableList.isEmpty) {
        return EmptyStateWidget(
          imagePath: Assets.icons.emptyTables.path,
          title: AppStrings.noTablesFoundTitle.tr,
          subtitle: AppStrings.addTablesToStart.tr,
        );
      }

      return LayoutBuilder(
        builder: (context, constraints) {
          // Account for horizontal padding (8px on each side = 16px total)
          final availableWidth = constraints.maxWidth - 16;
          const spacing = 10.0;

          int cardCount;
          if (Helpers.isMobile) {
            // For mobile, calculate based on available width
            // Minimum card width of 140px for mobile
            const minCardWidth = 140.0;
            cardCount =
                ((availableWidth + spacing) / (minCardWidth + spacing)).floor();
            // Ensure at least 2 and at most 3 cards per row on mobile
            cardCount = cardCount.clamp(2, 3);
          } else {
            // For desktop, use 220px minimum width for better fit
            cardCount = ((availableWidth + spacing) / (220 + spacing)).floor();
            // Ensure at least 2 cards per row
            cardCount = cardCount < 2 ? 2 : cardCount;
          }

          final cardWidth =
              (availableWidth - (spacing * (cardCount - 1))) / cardCount;

          return Padding(
            padding: const EdgeInsets.symmetric(horizontal: 8),
            child: Wrap(
              spacing: spacing,
              runSpacing: 12,
              children: controller.filteredTableList.map((table) {
                return SizedBox(
                  width: cardWidth,
                  child: TableCardWidget(
                    key: ValueKey(table.id),
                    table: table,
                  ),
                );
              }).toList(),
            ),
          );
        },
      );
    });
  }
}
