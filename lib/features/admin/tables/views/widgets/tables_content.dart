import 'package:vfoods/core/helpers/exports.dart';
import 'package:vfoods/features/admin/tables/controller/tables_controller.dart';

import 'package:vfoods/features/admin/tables/views/widgets/add_table_widget.dart';
import 'table_card_widget.dart';

class TablesContent extends GetView<TablesController> {
  const TablesContent({super.key});

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        if (Helpers.isDesktop) const AdminHeaderWidget(),
        Expanded(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 18),
            child: Column(
              children: [
                Row(
                  children: [
                    Expanded(
                      child: AppTextField(
                          textEditingController: controller.searchTableCtrl,
                          hintText: AppStrings.enterTableNumberOrLocation),
                    ),
                    horizontalSpace10,
                    ActionButtonWidget(
                      onPressed: () {
                        Get.to(
                          () => const AddTableContent(),
                        );
                      },
                      buttonText: AppStrings.addMenu,
                    ),
                  ],
                ),
                verticalSpace10,
                Expanded(child: _buildTableList()),
              ],
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildTableList() {
    return Obx(() {
      if (controller.tableList.isEmpty) {
        return const Center(child: Text('No tables found.'));
      }

      return SingleChildScrollView(
        child: Wrap(
          alignment: Helpers.isDesktop
              ? WrapAlignment.start
              : WrapAlignment.spaceEvenly,
          spacing: 10,
          runSpacing: 10,
          children: controller.tableList
              .map((table) => TableCardWidget(
                    key: ValueKey(table.id),
                    table: table,
                  ))
              .toList(),
        ),
      );
    });
  }
}
