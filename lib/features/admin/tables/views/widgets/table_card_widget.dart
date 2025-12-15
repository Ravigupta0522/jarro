import 'package:vfoods/core/helpers/exports.dart';
import 'package:vfoods/core/models/response_model/table/table_response.dart';
import 'package:vfoods/features/admin/tables/controller/tables_controller.dart';
import 'package:vfoods/core/common/widgets/confirmation_dialog.dart';

class TableCardWidget extends GetWidget<TablesController> {
  final TableModel table;
  const TableCardWidget({super.key, required this.table});

  Color get _statusColor {
    switch (table.status?.toLowerCase()) {
      case 'available':
        return AppColors.green;
      case 'occupied':
        return AppColors.red;
      case 'reserved':
        return AppColors.orange;
      default:
        return AppColors.grey;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: _statusColor.withOpacity(0.3), width: 2),
        boxShadow: [
          BoxShadow(
            color: _statusColor.withOpacity(0.1),
            blurRadius: 12,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Row(
                children: [
                  Container(
                    padding: const EdgeInsets.all(10),
                    decoration: BoxDecoration(
                      color: _statusColor.withOpacity(0.15),
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: Icon(
                      Icons.table_restaurant,
                      color: _statusColor,
                      size: 20,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Text(
                    table.tableNumber ?? '',
                    style: f18BoldBlack,
                  ),
                ],
              ),
              _buildStatusDropdown(),
            ],
          ),
          const SizedBox(height: 16),
          _buildInfoRow(Icons.people, "Capacity: ${table.capacity}"),
          const SizedBox(height: 8),
          _buildInfoRow(
              Icons.location_on, "Location: ${table.location ?? 'N/A'}"),
          if (table.pricePerHour != null) ...[
            const SizedBox(height: 8),
            _buildInfoRow(Icons.currency_rupee, "₹${table.pricePerHour}/hr"),
          ],
          if (table.amenities != null && table.amenities!.isNotEmpty) ...[
            const SizedBox(height: 12),
            Wrap(
              spacing: 6,
              runSpacing: 6,
              children: table.amenities!.map((amenity) {
                return Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                  decoration: BoxDecoration(
                    color: AppColors.primary.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(6),
                    border:
                        Border.all(color: AppColors.primary.withOpacity(0.3)),
                  ),
                  child: Text(
                    amenity,
                    style: f12RegularBlack.copyWith(color: AppColors.primary),
                  ),
                );
              }).toList(),
            ),
          ],
          const SizedBox(height: 16),
          Row(
            children: [
              Expanded(
                child: OutlinedButton.icon(
                  onPressed: () => controller.onEditTableTap(table),
                  icon: const Icon(Icons.edit, size: 16),
                  label: const Text('Edit'),
                  style: OutlinedButton.styleFrom(
                    foregroundColor: AppColors.primary,
                    side: BorderSide(color: AppColors.primary.withOpacity(0.5)),
                  ),
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: OutlinedButton.icon(
                  onPressed: () {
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
                  icon: const Icon(Icons.delete, size: 16),
                  label: const Text('Delete'),
                  style: OutlinedButton.styleFrom(
                    foregroundColor: AppColors.red,
                    side: BorderSide(color: AppColors.red.withOpacity(0.5)),
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildInfoRow(IconData icon, String text) {
    return Row(
      children: [
        Icon(icon, size: 16, color: AppColors.grey),
        const SizedBox(width: 8),
        Text(text, style: f14RegularGrey),
      ],
    );
  }

  Widget _buildStatusDropdown() {
    return Obx(
      () => Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
        decoration: BoxDecoration(
          color: _statusColor,
          borderRadius: BorderRadius.circular(8),
        ),
        child: DropdownButtonHideUnderline(
          child: DropdownButton<String>(
            value: table.status?.toLowerCase(),
            isDense: true,
            dropdownColor: AppColors.white,
            icon: const Icon(Icons.arrow_drop_down,
                color: AppColors.white, size: 18),
            style: f12RegularWhite.copyWith(fontWeight: FontWeight.w600),
            onChanged: (value) {
              if (value != null) {
                controller.selectedTable.value = table;
                controller.selectedStatus.value = value;
                controller.tableNameCtrl.text = table.tableNumber ?? '';
                controller.locationCtrl.text = table.location ?? '';
                controller.capacity.value = table.capacity ?? 1;
                controller.pricePerHourCtrl.text =
                    table.pricePerHour?.toString() ?? '';
                controller.selectedAmenities.assignAll(table.amenities ?? []);
                controller.editTable();
              }
            },
            items: controller.statusList
                .map(
                  (status) => DropdownMenuItem(
                    value: status.toLowerCase(),
                    child: Text(status.capitalizeFirst ?? status),
                  ),
                )
                .toList(),
          ),
        ),
      ),
    );
  }
}
