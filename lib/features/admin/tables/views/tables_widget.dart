import 'package:vfoods/core/helpers/exports.dart';
import 'package:vfoods/features/admin/tables/controller/tables_controller.dart';
import 'package:vfoods/features/admin/tables/views/widgets/add_table.dart';

import 'widgets/table_card_widget.dart';

class TablesContent extends GetView<TablesController> {
  const TablesContent({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: Column(
        children: [
          if (Helpers.isDesktop) const AdminHeaderWidget(),
          Expanded(
            child: SingleChildScrollView(
              child: Column(
                children: [
                  // Search + Add button
                  Padding(
                    padding: const EdgeInsets.symmetric(
                        horizontal: 20.0, vertical: 10),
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
      ),
    );
  }

  Widget _buildTableList() {
    return Obx(() {
      if (controller.loading.value) {
        return Center(child: Helpers.getLoadingWidget());
      }

      if (controller.tableList.isEmpty) {
        return const Center(
            child: Column(children: [Text('No tables found.')]));
      }

      return Padding(
        padding: const EdgeInsets.all(5.0),
        child: LayoutBuilder(
          builder: (context, constraints) {
            double screenWidth = constraints.maxWidth;
            double horizontalPadding = 10.0; // Wrap spacing
            double cardWidth;
            if (screenWidth < 600) {
              // Two cards per row on mobile, account for spacing between them
              cardWidth = (screenWidth - horizontalPadding) / 2;
            } else if (Helpers.isDesktop) {
              cardWidth = 350;
            } else if (screenWidth < 900) {
              cardWidth = screenWidth - 40;
            } else {
              cardWidth = (screenWidth - 40) / 2;
            }
            return Wrap(
              alignment: Helpers.isDesktop
                  ? WrapAlignment.start
                  : WrapAlignment.center,
              spacing: horizontalPadding,
              runSpacing: 12,
              children: controller.tableList.map((table) {
                return Padding(
                  padding: const EdgeInsets.symmetric(vertical: 2),
                  child: SizedBox(
                    width: cardWidth,
                    child: TableCardWidget(
                      key: ValueKey(table.id),
                      table: table,
                    ),
                  ),
                );
              }).toList(),
            );
          },
        ),
      );
    });
  }
}
