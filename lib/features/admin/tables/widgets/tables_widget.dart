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
              child: SingleChildScrollView(
                child: Column(
                  children: [
                    // Search + Add button
                    Padding(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 20.0, vertical: 16),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          const Expanded(
                            child: AppTextField(
                              hintText: AppStrings.searchTable,
                              hintStyle: f14BoldGrey,
                            ),
                          ),
                          horizontalSpace10,
                          ActionButtonWidget(
                            onPressed: () {
                              Get.to(() => const AddTableScreen());
                            },
                            buttonText: AppStrings.addTable,
                          ),
                        ],
                      ),
                    ),
                    verticalSpace10,

                    // Table list
                    _buildTableList(),
                  ],
                ),
              ),
            ),
          ],
        );
      }),
    );
  }

  Widget _buildTableList() {
    return Obx(() {
      if (controller.tableList.isEmpty) {
        return EmptyStateWidget(
          imagePath: Assets.icons.emptyTables.path,
          title: 'No Tables Found',
          subtitle: 'Add tables to start managing your restaurant seating',
        );
      }

      return Padding(
        padding: const EdgeInsets.all(5.0),
        child: Wrap(
          alignment: Helpers.isDesktop
              ? WrapAlignment.start
              : WrapAlignment.spaceEvenly,
          spacing: 10,
          runSpacing: 12,
          children: controller.tableList.map((table) {
            return LayoutBuilder(
              builder: (context, constraints) {
                double cardWidth;

                if (Helpers.isDesktop) {
                  cardWidth = 350;
                } else {
                  double screenWidth = MediaQuery.of(context).size.width;
                  cardWidth = (screenWidth - 30) / 2;
                }

                return SizedBox(
                  width: cardWidth,
                  child: TableCardWidget(
                    key: ValueKey(table.id),
                    table: table,
                  ),
                );
              },
            );
          }).toList(),
        ),
      );
    });
  }
}
