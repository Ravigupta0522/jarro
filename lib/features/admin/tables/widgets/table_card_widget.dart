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
          verticalSpace16,
          _buildTableInfoSection(),
          verticalSpace16,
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
            horizontalSpace12,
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
          verticalSpace8,
          _buildInfoRow(
            Icons.location_on,
            "Location: ${latestTable.location ?? 'N/A'}",
          ),
          if (latestTable.pricePerHour != null &&
              latestTable.pricePerHour! > 0) ...[
            verticalSpace8,
            _buildInfoRow(
              Icons.currency_rupee,
              "₹${latestTable.pricePerHour}/hr",
            ),
          ],
          if (latestTable.amenities != null &&
              latestTable.amenities!.isNotEmpty) ...[
            verticalSpace12,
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
        horizontalSpace8,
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
        horizontalSpace8,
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
        title: AppStrings.deleteTable,
        message:
            '${AppStrings.areYouSureYouWantToDeleteTable} ${table.tableNumber}?',
        onConfirm: () {
          controller.deleteTable(table);
          Get.back();
        },
      ),
    );
  }

  void _showQrCode() {
    // Get latest table data from controller's list
    final latestTable = controller.tableList.firstWhereOrNull(
          (t) => t.id == table.id,
        ) ??
        table;

    final qrData = latestTable.qrCodeUrl ?? AppStrings.noQrCodeUrlAvailable;

    Get.dialog(
      Dialog(
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(20),
        ),
        child: Container(
          width: 450,
          padding: const EdgeInsets.all(24),
          decoration: BoxDecoration(
            gradient: const LinearGradient(
              colors: [
                Color.fromARGB(255, 27, 35, 125),
                AppColors.white,
              ],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
            borderRadius: BorderRadius.circular(20),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Image.asset(
                Assets.icons.logo.path,
                height: 90,
                width: 90,
              ),
              horizontalSpace12,
              Text(
                AppStrings.restaurant,
                style: f16BoldBlack.copyWith(
                  color: const Color.fromARGB(255, 18, 17, 17),
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                ),
              ),
              verticalSpace12,
              Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    colors: [AppColors.blue, AppColors.orange.withOpacity(0.8)],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Icon(
                      Icons.table_restaurant,
                      color: Colors.white,
                      size: 24,
                    ),
                    horizontalSpace12,
                    Text(
                      latestTable.tableNumber ?? AppStrings.table,
                      style: f18BoldWhite.copyWith(fontSize: 20),
                    ),
                  ],
                ),
              ),
              verticalSpace25,

              // QR Code
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(
                    color: AppColors.primary.withOpacity(0.2),
                    width: 2,
                  ),
                  boxShadow: [
                    BoxShadow(
                      color: AppColors.primary.withOpacity(0.1),
                      blurRadius: 10,
                      offset: const Offset(0, 4),
                    ),
                  ],
                ),
                child: QrImageView(
                  data: qrData,
                  version: QrVersions.auto,
                  size: 280,
                  backgroundColor: AppColors.white,
                ),
              ),
              const SizedBox(height: 24),

              // Welcoming Message
              Column(
                children: [
                  Text(
                    AppStrings.scanToExperience,
                    style: f16BoldBlack.copyWith(
                      color: AppColors.primary,
                      fontSize: 18,
                    ),
                  ),
                  verticalSpace8,
                  Text(
                    AppStrings.scanToExperienceMessage,
                    textAlign: TextAlign.center,
                    style: f14RegularGrey.copyWith(
                      color: const Color.fromARGB(255, 18, 17, 17),
                      height: 1.5,
                    ),
                  ),
                ],
              ),
              verticalSpace5,
              Center(
                child: TextButton(
                  onPressed: () {},
                  child: Text(
                    AppStrings.jarro,
                    style: f16BoldBlack.copyWith(
                      color: AppColors.primary,
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ),
              Text(
                AppStrings.jarroMessage,
                style: f16BoldBlack.copyWith(
                  color: AppColors.primary,
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                ),
              ),
              verticalSpace25,
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  _textAction(
                    icon: Icons.share,
                    text: AppStrings.shareQr,
                    onTap: () {},
                  ),
                  const SizedBox(width: 24),
                  _textAction(
                    icon: Icons.download,
                    text: AppStrings.saveQr,
                    onTap: () {},
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _textAction({
    required IconData icon,
    required String text,
    required VoidCallback onTap,
  }) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(12),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
        child: Row(
          children: [
            Icon(
              icon,
              size: 18,
              color: AppColors.primary,
            ),
            const SizedBox(width: 6),
            Text(
              text,
              style: f14RegularGrey.copyWith(
                color: AppColors.primary,
                fontWeight: FontWeight.w600,
              ),
            ),
          ],
        ),
      ),
    );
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
