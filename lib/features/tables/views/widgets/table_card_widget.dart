import 'package:vfoods/core/common/widgets/confirmation_dialog.dart';
import 'package:vfoods/core/models/response_model/table/table_response.dart';
import 'package:vfoods/features/tables/tables_controller.dart';
import 'package:vfoods/features/tables/views/widgets/add_table.dart';

import '../../../../core/helpers/exports.dart';

class TableCardWidget extends GetWidget<TablesController> {
  final TableModel table;

  const TableCardWidget({super.key, required this.table});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      margin: const EdgeInsets.all(10),
      decoration: BoxDecoration(
        color: AppColors.white,
        borderRadius: BorderRadius.circular(12),
        boxShadow: [
          BoxShadow(
              color: Colors.grey.shade300, blurRadius: 5, spreadRadius: 2),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Row(
            children: [
              Text(
                table.tableNumber ?? "",
                style:
                    const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
              ),
              const Spacer(),
              Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                decoration: BoxDecoration(
                  // color: statusColor.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Text(
                  table.status ?? "",
                  style: const TextStyle(
                      // color: statusColor,
                      fontWeight: FontWeight.bold),
                ),
              ),
            ],
          ),
          const SizedBox(height: 5),
          Text("Capacity: ${table.capacity}", style: f14RegularGrey),
          Text("Location: ${table.location}", style: f14RegularGrey),
          Row(
            children: [
              InkWell(
                onTap: () {
                  controller.selectedTable(table);
                  controller.tableNameCtrl.text = table.tableNumber ?? '';
                  controller.locationCtrl.text = table.location ?? '';
                  controller.selectedStatus.value = table.status?.toLowerCase();
                  // controller.selectedStatus(table.status?.toLowerCase());
                  controller.capacity.value = table.capacity!;

                  Get.to(() => const AddTableScreen());
                },
                child: const Icon(
                  Icons.edit,
                  color: AppColors.primary,
                ),
              ),
              InkWell(
                onTap: () {
                  Get.dialog(ConfirmationDialog(
                    onConfirm: () => controller.deleteTable(table),
                    message: AppStrings.deleteConfirmMessage,
                  ));
                },
                child: const Icon(
                  Icons.delete,
                  color: AppColors.red,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
