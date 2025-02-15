import 'package:vfoods/core/helpers/exports.dart';
import 'package:vfoods/features/tables/tables_controller.dart';
import 'package:vfoods/features/tables/views/widgets/table_search_bar_widget.dart';

import 'table_card_widget.dart';

class TablesWidget extends GetView<TablesController> {
  const TablesWidget({super.key});
  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Padding(
        padding: const EdgeInsets.all(8.0),
        child: ListView(
          children: const [
            Column(
              children: [
                TableSearchBarWidget(),
                SizedBox(
                  height: 10,
                ),
                Wrap(
                  children: [
                    TableCardWidget(
                      tableName: "Table #1",
                      status: "Available",
                      statusColor: Colors.green,
                      capacity: "4 People",
                      location: "Main Hall",
                    ),
                    TableCardWidget(
                      tableName: "Table #2",
                      status: "Occupied",
                      statusColor: Colors.red,
                      capacity: "6 People",
                      location: "Window Side",
                    ),
                  ],
                )
              ],
            ),
          ],
        ),
      ),
    );
  }
}
