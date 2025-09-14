import 'package:vfoods/core/helpers/exports.dart';
import 'package:vfoods/features/admin/tables/admin_tables_controller.dart';
import 'table_card_widget.dart';

class AdminTablesContent extends GetView<AdminTablesController> {
  const AdminTablesContent({super.key});

  @override
  Widget build(BuildContext context) {
    return ListView(
      children: [
        if (Helpers.isDesktop) const AdminHeaderWidget(),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 18),
          child: Column(
            children: [
              const TableSearchBarWidget(),
              verticalSpace10,
              _buildTableList(),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildTableList() {
    return SizedBox(
      width: double.infinity,
      child: Obx(() {
        if (controller.loading()) {
          return Center(child: Helpers.getLoadingWidget());
        }

        if (controller.filteredTableList.isEmpty) {
          return const Center(child: Text('No tables found.'));
        }

        return Wrap(
          alignment: Helpers.isDesktop
              ? WrapAlignment.start
              : WrapAlignment.spaceEvenly,
          runSpacing: 10,
          children: controller.filteredTableList
              .map((table) => TableCardWidget(
                    key: ValueKey(table.id),
                    table: table,
                  ))
              .toList(),
        );
      }),
    );
  }
}

class TableSearchBarWidget extends StatelessWidget {
  const TableSearchBarWidget({super.key});

  @override
  Widget build(BuildContext context) {
    final controller = Get.find<AdminTablesController>();
    final TextEditingController searchCtrl = TextEditingController();
    final RxBool hasText = false.obs;

    void _onSearchChanged(String value) {
      hasText.value = value.isNotEmpty;
      controller.filterTables(value);
    }

    void _onClearSearch() {
      searchCtrl.clear();
      hasText.value = false;
      controller.filterTables('');
    }

    return Obx(
      () => AppTextField(
        textEditingController: searchCtrl,
        hintText: "Search by Table Number or Location",
        isRequired: false,
        onTextChanged: _onSearchChanged,
        suffixIcon: hasText.value ? Icons.close : Icons.search,
        onSuffixIconPressed: hasText.value ? _onClearSearch : null,
      ),
    );
  }
}
