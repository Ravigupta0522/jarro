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
    return Obx(() {
      // Get latest table data from controller's list
      final latestTable = controller.tableList.firstWhereOrNull(
            (t) => t.id == table.id,
          ) ??
          table;

      return Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _buildInfoRow(Icons.people, "Capacity: ${latestTable.capacity}"),
          const SizedBox(height: 8),
          _buildInfoRow(
            Icons.location_on,
            "Location: ${latestTable.location ?? 'N/A'}",
          ),
          if (latestTable.pricePerHour != null &&
              latestTable.pricePerHour! > 0) ...[
            const SizedBox(height: 8),
            _buildInfoRow(
              Icons.currency_rupee,
              "₹${latestTable.pricePerHour}/hr",
            ),
          ],
          if (latestTable.amenities != null &&
              latestTable.amenities!.isNotEmpty) ...[
            const SizedBox(height: 12),
            _buildAmenitiesSection(latestTable.amenities!),
          ],
        ],
      );
    });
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

  Widget _buildAmenitiesSection(List<String> amenities) {
    return Wrap(
      spacing: 6,
      runSpacing: 6,
      children: amenities.map((amenity) {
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
    return Obx(() {
      // Get latest table data from controller's list
      final latestTable = controller.tableList.firstWhereOrNull(
            (t) => t.id == table.id,
          ) ??
          table;

      return Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
        decoration: BoxDecoration(
          color: Helpers.tableStatusColor(latestTable.status ?? ''),
          borderRadius: BorderRadius.circular(8),
        ),
        child: DropdownButtonHideUnderline(
          child: DropdownButton<String>(
            value: latestTable.status?.toLowerCase(),
            isDense: true,
            dropdownColor:
                AppColors.primary, // Primary color background for white text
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
                    child: Text(
                      status.capitalizeFirst ?? status,
                      style:
                          f14RegularWhite, // White text on primary background
                    ),
                  ),
                )
                .toList(),
          ),
        ),
      );
    });
  }

  void _onStatusChanged(String? value) {
    if (value == null) return;

    // Get latest table data to check current status
    final latestTable = controller.tableList.firstWhereOrNull(
          (t) => t.id == table.id,
        ) ??
        table;

    // Don't call API if status hasn't changed
    if (latestTable.status?.toLowerCase() == value.toLowerCase()) {
      return;
    }

    controller.selectedTable.value = latestTable;
    controller.selectedStatus.value = value;
    controller.tableNameCtrl.text = latestTable.tableNumber ?? '';
    controller.locationCtrl.text = latestTable.location ?? '';
    controller.capacity.value = latestTable.capacity ?? 1;
    controller.pricePerHourCtrl.text =
        latestTable.pricePerHour?.toString() ?? '';
    controller.selectedAmenities.assignAll(latestTable.amenities ?? []);

    controller.editTable();
  }
}
