import 'package:vfoods/core/helpers/exports.dart';
import 'package:vfoods/features/admin/tables/tables_controller.dart';
import 'package:vfoods/features/admin/tables/views/widgets/table_search_bar_widget.dart';
import 'table_card_widget.dart';

class TablesContent extends GetView<TablesController> {
  const TablesContent({super.key});
  @override
  Widget build(BuildContext context) {
    return ListView(
      children: [
        if (Helpers.isDesktop) const AdminHeaderWidget(),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 18),
          child: Column(
            children: [
              searchBar(),
              verticalSpace10,
              SizedBox(
                width: double.infinity,
                child: Obx(() => controller.loading()
                    ? Center(
                        child: Helpers.getLoadingWidget(),
                      )
                    : Wrap(
                        alignment: Helpers.isDesktop
                            ? WrapAlignment.start
                            : WrapAlignment.spaceEvenly,
                        runSpacing: 10,
                        children: controller.tableList
                            .map((e) => TableCardWidget(
                                  table: e,
                                ))
                            .toList())),
              )
            ],
          ),
        ),
      ],
    );
  }

  TableSearchBarWidget searchBar() => const TableSearchBarWidget();
}
