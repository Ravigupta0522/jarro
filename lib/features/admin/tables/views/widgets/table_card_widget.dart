import 'package:vfoods/core/common/widgets/confirmation_dialog.dart';
import 'package:vfoods/core/models/response_model/table/table_response.dart';
import 'package:vfoods/features/admin/tables/admin_tables_controller.dart';
import 'package:vfoods/features/admin/tables/views/widgets/add_table.dart';
import '../../../../../core/helpers/exports.dart';

class TableCardWidget extends GetWidget<AdminTablesController> {
  final TableModel table;

  const TableCardWidget({super.key, required this.table});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 320,
      padding: const EdgeInsets.all(16),
      margin: const EdgeInsets.all(10),
      decoration: _containerDecoration(),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          _buildHeader(),
          verticalSpace5,
          _buildInfoRow(AppStrings.capacity, table.capacity.toString()),
          _buildInfoRow(AppStrings.location, table.location ?? ""),
          const SizedBox(height: 10),
          _buildActionRow(),
        ],
      ),
    );
  }

  BoxDecoration _containerDecoration() {
    return BoxDecoration(
      color: AppColors.white,
      borderRadius: BorderRadius.circular(12),
      boxShadow: [
        BoxShadow(
          color: Colors.grey.shade300,
          blurRadius: 5,
          spreadRadius: 2,
        ),
      ],
    );
  }

  Widget _buildHeader() {
    return Row(
      children: [
        Text(table.tableNumber ?? "", style: f16BoldBlack),
        const Spacer(),
        _buildStatusDropdown()
      ],
    );
  }

  Widget _buildStatusDropdown() {
    return Obx(
      () => Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
        decoration: BoxDecoration(
          color: AppColors.grey100,
          borderRadius: BorderRadius.circular(12),
        ),
        child: DropdownButton<String>(
          value: table.status?.toLowerCase(), // <-- use table.status directly
          underline: const SizedBox(),
          isDense: true,
          onChanged: (value) {
            if (value != null) {
              controller.selectedTable.value = table;
              controller.selectedStatus.value = value;

              controller.tableNameCtrl.text = table.tableNumber ?? '';
              controller.locationCtrl.text = table.location ?? '';
              controller.capacity.value = table.capacity ?? 1;

              controller.editTable();
            }
          },
          items: controller.statusList
              .map((status) => DropdownMenuItem(
                    value: status.toLowerCase(),
                    child: Text(
                      status.capitalizeFirst ?? status,
                      style: f14BoldBlack,
                    ),
                  ))
              .toList(),
        ),
      ),
    );
  }

  Widget _buildInfoRow(String title, String value) {
    return Text("$title $value", style: f14RegularGrey);
  }

  Widget _buildActionRow() {
    return Row(
      children: [
        InkWell(
          onTap: _onEdit,
          child: const Icon(Icons.edit, color: AppColors.primary),
        ),
        const SizedBox(width: 16),
        InkWell(
          onTap: _onDelete,
          child: const Icon(Icons.delete, color: AppColors.red),
        ),
      ],
    );
  }

  void _onEdit() {
    controller.selectedTable(table);
    controller.tableNameCtrl.text = table.tableNumber ?? '';
    controller.locationCtrl.text = table.location ?? '';
    controller.selectedStatus.value = table.status?.toLowerCase();
    controller.capacity.value = table.capacity ?? 0;

    Get.to(() => const AddTableScreen());
  }

  void _onDelete() {
    Get.dialog(
      ConfirmationDialog(
        onConfirm: () => controller.deleteTable(table),
        message: AppStrings.deleteConfirmMessage,
      ),
    );
  }
}
