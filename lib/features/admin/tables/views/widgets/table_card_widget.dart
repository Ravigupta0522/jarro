import 'package:vfoods/core/helpers/exports.dart';
import 'package:vfoods/core/models/response_model/table/table_response.dart';
import 'package:vfoods/features/admin/tables/controller/tables_controller.dart';
import 'package:vfoods/core/common/widgets/confirmation_dialog.dart';

class TableCardWidget extends GetWidget<TablesController> {
  final TableModel table;
  const TableCardWidget({super.key, required this.table});

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        double containerWidth = constraints.maxWidth >= 600
            ? (constraints.maxWidth / 2) - 12
            : constraints.maxWidth;

        return Container(
          width: containerWidth,
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
          decoration: BoxDecoration(
            color: AppColors.white,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: Colors.grey.shade200, width: 2),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(0.05),
                blurRadius: 10,
                spreadRadius: 2,
                offset: const Offset(0, 4),
              ),
            ],
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              tableInfo(containerWidth),
              const SizedBox(height: 18),
              editDeleteStatusButtons(containerWidth),
            ],
          ),
        );
      },
    );
  }

  Widget tableInfo(double containerWidth) {
    double imageSize = containerWidth * 0.20; // image size responsive
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        tableDetails(),
        Flexible(
          flex: 0,
          child: SvgPicture.asset(
            Assets.svg.tables.path,
            height: imageSize,
            width: imageSize,
            fit: BoxFit.contain,
            color: AppColors.grey,
          ),
        ),
      ],
    );
  }

  Widget tableDetails() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        AutoSizeText(
          table.tableNumber ?? '',
          style: f20BoldBlack,
          maxLines: 1,
          maxFontSize: 20,
          minFontSize: 16,
        ),
        verticalSpace12,
        AutoSizeText(
          "Capacity : ${table.capacity}",
          style: f16BoldGrey,
          maxLines: 1,
          minFontSize: 12,
          maxFontSize: 16,
        ),
        verticalSpace6,
        Row(
          children: [
            const AutoSizeText(
              "Location :",
              style: f16BoldGrey,
              maxLines: 1,
              minFontSize: 12,
              maxFontSize: 16,
            ),
            AutoSizeText(
              " ${table.location.toString()}",
              style: f16BoldGrey,
              maxLines: 2,
              minFontSize: 12,
              maxFontSize: 16,
            ),
          ],
        ),
      ],
    );
  }

  Widget editDeleteStatusButtons(double containerWidth) {
    double iconSize = containerWidth * 0.09; // responsive icons
    double dropdownWidth = containerWidth * 0.4; // responsive dropdown
    return Row(
      children: [
        Row(
          children: [
            InkWell(
              onTap: () => controller.onEditTableTap(table),
              borderRadius: BorderRadius.circular(8),
              child: Icon(Icons.edit, size: iconSize, color: AppColors.black54),
            ),
            horizontalSpace10,
            InkWell(
              onTap: () {
                Get.dialog(
                  ConfirmationDialog(
                    title: 'Delete Table',
                    message:
                        'Are you sure you want to delete table ${table.tableNumber}?',
                    onConfirm: () {
                      controller.deleteTable(table);
                      Get.back();
                    },
                  ),
                );
              },
              borderRadius: BorderRadius.circular(8),
              child: Icon(Icons.delete, size: iconSize, color: AppColors.red),
            ),
          ],
        ),
        const Spacer(),
        statusDropdown(dropdownWidth),
      ],
    );
  }

  Widget statusDropdown(double dropdownWidth) {
    return Obx(
      () => IntrinsicWidth(
        child: Container(
          width: dropdownWidth,
          padding: const EdgeInsets.symmetric(horizontal: 15, vertical: 6),
          decoration: BoxDecoration(
            color: AppColors.red.withOpacity(0.1),
            borderRadius: BorderRadius.circular(12),
          ),
          child: DropdownButtonHideUnderline(
            child: DropdownButton<String>(
              value: table.status?.toLowerCase(),
              isDense: true,
              dropdownColor: AppColors.white,
              icon: const Icon(
                Icons.keyboard_arrow_down,
                color: AppColors.black54,
              ),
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
                  .map(
                    (status) => DropdownMenuItem(
                      value: status.toLowerCase(),
                      child: AutoSizeText(
                        status.capitalizeFirst ?? status,
                        style: f12BoldBlack,
                        maxLines: 1,
                        minFontSize: 10,
                        maxFontSize: 12,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                  )
                  .toList(),
            ),
          ),
        ),
      ),
    );
  }
}
