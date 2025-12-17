import 'package:qr_flutter/qr_flutter.dart';
import 'package:vfoods/core/helpers/exports.dart';
import 'package:vfoods/core/models/response_model/table/table_response.dart';
import 'package:vfoods/features/admin/tables/controller/tables_controller.dart';
import 'package:vfoods/core/common/widgets/confirmation_dialog.dart';

class TableCardWidget extends GetWidget<TablesController> {
  final TableModel table;
  const TableCardWidget({super.key, required this.table});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: _buildCardDecoration(),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _buildHeaderSection(),
          const SizedBox(height: 16),
          _buildTableInfoSection(),
          const SizedBox(height: 16),
          _buildActionButtons(),
        ],
      ),
    );
  }

  // ---------------- CARD DECORATION ----------------
  BoxDecoration _buildCardDecoration() {
    final color = Helpers.tableStatusColor(table.status ?? '');
    return BoxDecoration(
      color: AppColors.white,
      borderRadius: BorderRadius.circular(16),
      border: Border.all(color: color.withOpacity(0.3), width: 2),
      boxShadow: [
        BoxShadow(
          color: color.withOpacity(0.1),
          blurRadius: 12,
          offset: const Offset(0, 4),
        ),
      ],
    );
  }

  // ---------------- HEADER SECTION ----------------
  Widget _buildHeaderSection() {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Row(
          children: [
            _buildTableIcon(),
            const SizedBox(width: 12),
            Text(table.tableNumber ?? '', style: f18BoldBlack),
          ],
        ),
        _buildStatusDropdown(),
      ],
    );
  }

  Widget _buildTableIcon() {
    final color = Helpers.tableStatusColor(table.status ?? '');
    return Container(
      padding: const EdgeInsets.all(10),
      decoration: BoxDecoration(
        color: color.withOpacity(0.15),
        borderRadius: BorderRadius.circular(10),
      ),
      child: Icon(
        Icons.table_restaurant,
        color: color,
        size: 20,
      ),
    );
  }

  // ---------------- TABLE INFO SECTION ----------------
  Widget _buildTableInfoSection() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _buildInfoRow(Icons.people, "Capacity: ${table.capacity}"),
        const SizedBox(height: 8),
        _buildInfoRow(
          Icons.location_on,
          "Location: ${table.location ?? 'N/A'}",
        ),
        if (table.pricePerHour != null) ...[
          const SizedBox(height: 8),
          _buildInfoRow(
            Icons.currency_rupee,
            "₹${table.pricePerHour}/hr",
          ),
        ],
        if (table.amenities != null && table.amenities!.isNotEmpty) ...[
          const SizedBox(height: 12),
          _buildAmenitiesSection(),
        ],
      ],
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

  Widget _buildAmenitiesSection() {
    return Wrap(
      spacing: 6,
      runSpacing: 6,
      children: table.amenities!.map((amenity) {
        return Container(
          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
          decoration: BoxDecoration(
            color: AppColors.primary.withOpacity(0.1),
            borderRadius: BorderRadius.circular(6),
            border: Border.all(
              color: AppColors.primary.withOpacity(0.3),
            ),
          ),
          child: Text(
            amenity,
            style: f12RegularBlack.copyWith(color: AppColors.primary),
          ),
        );
      }).toList(),
    );
  }

  // ---------------- ACTION BUTTONS ----------------
  Widget _buildActionButtons() {
    return Row(
      children: [
        IconButton(
          onPressed: () => controller.onEditTableTap(table),
          icon: const Icon(
            Icons.edit,
            size: 20,
            weight: 15,
          ),
        ),
        const SizedBox(width: 8),
        IconButton(
          onPressed: _showDeleteConfirmation,
          icon: const Icon(
            Icons.delete,
            size: 20,
            weight: 15,
          ),
        ),
        const SizedBox(width: 8),
        IconButton(
          onPressed: _showQrCode,
          icon: const Icon(
            Icons.qr_code,
            size: 20,
            weight: 15,
          ),
        ),
      ],
    );
  }

  void _showDeleteConfirmation() {
    Get.dialog(
      ConfirmationDialog(
        title: 'Delete Table',
        message: 'Are you sure you want to delete table ${table.tableNumber}?',
        onConfirm: () {
          controller.deleteTable(table);
          Get.back();
        },
      ),
    );
  }

  void _showQrCode() {
    Get.dialog(Dialog(
        child: SizedBox(
      width: 450,
      height: 450,
      child: Center(
        child: Obx(
          () => QrImageView(
            data: controller.qrModel.value.data,
            version: QrVersions.auto,
            size: 300,
          ),
        ),
      ),
    )));
  }

  // ---------------- STATUS DROPDOWN ----------------
  Widget _buildStatusDropdown() {
    return Obx(
      () => Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
        decoration: BoxDecoration(
          color: Helpers.tableStatusColor(table.status ?? ''),
          borderRadius: BorderRadius.circular(8),
        ),
        child: DropdownButtonHideUnderline(
          child: DropdownButton<String>(
            value: table.status?.toLowerCase(),
            isDense: true,
            dropdownColor: AppColors.white,
            icon: const Icon(
              Icons.arrow_drop_down,
              color: AppColors.white,
              size: 18,
            ),
            style: f12RegularWhite.copyWith(fontWeight: FontWeight.w600),
            onChanged: _onStatusChanged,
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

  void _onStatusChanged(String? value) {
    if (value == null) return;

    controller.selectedTable.value = table;
    controller.selectedStatus.value = value;
    controller.tableNameCtrl.text = table.tableNumber ?? '';
    controller.locationCtrl.text = table.location ?? '';
    controller.capacity.value = table.capacity ?? 1;
    controller.pricePerHourCtrl.text = table.pricePerHour?.toString() ?? '';
    controller.selectedAmenities.assignAll(table.amenities ?? []);

    controller.editTable();
  }
}
