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
        backgroundColor:
            Colors.transparent, // Transparent background for dialog
        child: LayoutBuilder(
          builder: (context, constraints) {
            final isMobile = Helpers.isMobile;
            final dialogWidth =
                isMobile ? MediaQuery.of(context).size.width * 0.95 : 450.0;

            return Center(
              child: SingleChildScrollView(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    RepaintBoundary(
                      key: controller.qrKey,
                      child: Container(
                        width: dialogWidth,
                        padding: EdgeInsets.symmetric(
                          vertical: isMobile ? 30 : 40,
                          horizontal: isMobile ? 20 : 30,
                        ),
                        decoration: BoxDecoration(
                          gradient: const LinearGradient(
                            colors: [
                              Color(0xFF1B237D), // Dark Blue
                              Color(0xFF4A4E91), // Mid Blue
                              Color(0xFF9EA1D4), // Light Blue/Purple
                            ],
                            begin: Alignment.topCenter,
                            end: Alignment.bottomCenter,
                          ),
                          borderRadius: BorderRadius.circular(24),
                        ),
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            // Logo
                            Obx(() => controller.authController.restaurant.value
                                        ?.logoUrl !=
                                    null
                                ? ClipRRect(
                                    borderRadius: BorderRadius.circular(12),
                                    child: Image.network(
                                      controller.authController.restaurant
                                          .value!.logoUrl!,
                                      height: isMobile ? 60 : 80,
                                      errorBuilder:
                                          (context, error, stackTrace) =>
                                              Image.asset(
                                        Assets.icons.logo.path,
                                        height: isMobile ? 60 : 80,
                                      ),
                                    ),
                                  )
                                : Image.asset(
                                    Assets.icons.logo.path,
                                    height: isMobile ? 60 : 80,
                                  )),
                            verticalSpace10,

                            // Restaurant Name
                            Obx(() => Text(
                                  controller.authController.restaurant.value
                                          ?.name ??
                                      AppStrings.restaurant,
                                  style: f18BoldWhite.copyWith(
                                    fontSize: isMobile ? 22 : 26,
                                    fontWeight: FontWeight.w600,
                                    letterSpacing: 0.5,
                                  ),
                                )),
                            verticalSpace5,

                            // Table Indicator
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 24,
                                vertical: 10,
                              ),
                              decoration: BoxDecoration(
                                gradient: const LinearGradient(
                                  colors: [
                                    Color(0xFF3498DB), // Sky Blue
                                    Color(0xFFE74C3C), // Soft Red
                                  ],
                                  begin: Alignment.centerLeft,
                                  end: Alignment.centerRight,
                                ),
                                borderRadius: BorderRadius.circular(12),
                              ),
                              child: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  const Icon(Icons.table_restaurant,
                                      color: Colors.white, size: 24),
                                  const SizedBox(width: 10),
                                  Text(
                                    latestTable.tableNumber ?? AppStrings.table,
                                    style: f18BoldWhite.copyWith(
                                      fontSize: 22,
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            verticalSpace20,

                            // QR Container
                            Container(
                              padding: const EdgeInsets.all(16),
                              decoration: BoxDecoration(
                                color: AppColors.white,
                                borderRadius: BorderRadius.circular(20),
                                boxShadow: [
                                  BoxShadow(
                                    color: AppColors.black.withOpacity(0.1),
                                    blurRadius: 20,
                                    offset: const Offset(0, 10),
                                  ),
                                ],
                              ),
                              child: QrImageView(
                                data: qrData,
                                version: QrVersions.auto,
                                size: isMobile ? 240 : 280,
                                backgroundColor: AppColors.white,
                              ),
                            ),
                            verticalSpace30,

                            // Scan Info
                            Text(
                              AppStrings.scanToExperience,
                              style: isMobile ? f18BoldWhite : f22BoldWhite,
                            ),

                            Text(
                              AppStrings.scanToExperienceMessage,
                              textAlign: TextAlign.center,
                              style:
                                  isMobile ? f14RegularBlack : f16RegularBlack,
                            ),
                            verticalSpace20,

                            // Footer
                            Text(
                              AppStrings.jarroMessage,
                              style: isMobile ? f12BoldWhite : f16BoldWhite,
                            ),
                          ],
                        ),
                      ),
                    ),
                    verticalSpace10,
                    RoundedButton(
                        onPressed: () {
                          controller.captureAndSaveQr();
                        },
                        text: AppStrings.shareQr,
                        width: isMobile ? 200 : 250,
                        height: isMobile ? 50 : 60,
                        backgroundColor: AppColors.primary,
                        foregroundColor: AppColors.white),
                    verticalSpace20,
                  ],
                ),
              ),
            );
          },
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
