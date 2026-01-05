import 'package:qr_flutter/qr_flutter.dart';
import 'package:vfoods/core/helpers/exports.dart';
import 'package:vfoods/core/models/response_model/table/table_response.dart';
import 'package:vfoods/features/admin/tables/controller/tables_controller.dart';
import 'package:vfoods/core/common/widgets/confirmation_dialog.dart';

import '../../../../core/helpers/constants.dart';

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
    final color = OrderStatusX.tableStatusColor(table.status ?? '');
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
      children: [
        _buildTableIcon(),
        horizontalSpace12,
        Text(table.tableNumber ?? '', style: f18BoldBlack),
        const Spacer(),
        _buildStatusDropdown(),
      ],
    );
  }

  Widget _buildTableIcon() {
    final color = OrderStatusX.tableStatusColor(table.status ?? '');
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
        Expanded(
          child: Text(
            text,
            style: f14RegularGrey,
            overflow: TextOverflow.ellipsis,
            maxLines: 1,
          ),
        ),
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
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      child: Row(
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
      ),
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
    final authController = Get.find<AuthController>();

    // Latest table data
    final latestTable = controller.tableList.firstWhereOrNull(
          (t) => t.id == table.id,
        ) ??
        table;

    final qrData = latestTable.qrCodeUrl ?? AppStrings.noQrCodeUrlAvailable;

    Get.dialog(
      Obx(() {
        final restaurant = authController.restaurant.value;

        if (restaurant == null) {
          return const Center(child: CircularProgressIndicator());
        }

        final isMobile = Helpers.isMobile;

        return Dialog(
          backgroundColor: Colors.transparent,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(20),
          ),
          child: Center(
            child: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  RepaintBoundary(
                    key: controller.qrKey,
                    child: Stack(
                      children: [
                        // ================= MAIN QR CARD =================
                        Container(
                          width: isMobile ? Get.width * 0.95 : 450,
                          padding: EdgeInsets.symmetric(
                            vertical: isMobile ? 30 : 40,
                            horizontal: isMobile ? 20 : 30,
                          ),
                          decoration: BoxDecoration(
                            gradient: const LinearGradient(
                              colors: [
                                Color(0xFF1B237D),
                                Color(0xFF4A4E91),
                                Color(0xFF9EA1D4),
                              ],
                              begin: Alignment.topCenter,
                              end: Alignment.bottomCenter,
                            ),
                            borderRadius: BorderRadius.circular(24),
                          ),
                          child: Column(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              // -------- Restaurant Logo --------
                              ClipRRect(
                                borderRadius: BorderRadius.circular(12),
                                child: (restaurant.logoUrl != null &&
                                        restaurant.logoUrl!.isNotEmpty)
                                    ? Image.network(
                                        '${AppConstants.baseUrl}/${restaurant.logoUrl}',
                                        height: isMobile ? 60 : 90,
                                        fit: BoxFit.contain,
                                        errorBuilder: (_, __, ___) =>
                                            _restaurantFallbackAvatar(
                                          restaurantName: restaurant.name,
                                          isMobile: isMobile,
                                        ),
                                      )
                                    : _restaurantFallbackAvatar(
                                        restaurantName: restaurant.name,
                                        isMobile: isMobile,
                                      ),
                              ),
                              verticalSpace10,

                              // -------- Restaurant Name --------
                              Text(
                                restaurant.name ?? AppStrings.restaurant,
                                style: f18BoldWhite.copyWith(
                                  fontSize: isMobile ? 22 : 26,
                                  fontWeight: FontWeight.w600,
                                  letterSpacing: 0.5,
                                ),
                              ),
                              verticalSpace10,

                              // -------- Table Badge --------
                              Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 24,
                                  vertical: 10,
                                ),
                                decoration: BoxDecoration(
                                  gradient: const LinearGradient(
                                    colors: [
                                      Color(0xFF3498DB),
                                      Color(0xFFE74C3C),
                                    ],
                                  ),
                                  borderRadius: BorderRadius.circular(12),
                                ),
                                child: Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    const Icon(
                                      Icons.table_restaurant,
                                      color: Colors.white,
                                      size: 22,
                                    ),
                                    const SizedBox(width: 8),
                                    Text(
                                      latestTable.tableNumber ??
                                          AppStrings.table,
                                      style: f18BoldWhite.copyWith(
                                        fontSize: 20,
                                        fontWeight: FontWeight.bold,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                              verticalSpace20,

                              // -------- QR Code --------
                              Container(
                                padding: const EdgeInsets.all(16),
                                decoration: BoxDecoration(
                                  color: AppColors.white,
                                  borderRadius: BorderRadius.circular(20),
                                  boxShadow: [
                                    BoxShadow(
                                      color: AppColors.black.withOpacity(0.12),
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

                              // -------- Footer Text --------
                              Text(
                                AppStrings.scanToExperience,
                                style: isMobile ? f18BoldWhite : f22BoldWhite,
                              ),
                              verticalSpace5,
                              Text(
                                AppStrings.scanToExperienceMessage,
                                textAlign: TextAlign.center,
                                style: isMobile
                                    ? f14RegularWhite
                                    : f16RegularWhite,
                              ),
                              verticalSpace20,
                              Text(
                                AppStrings.jarroMessage,
                                style: isMobile ? f12BoldWhite : f16BoldWhite,
                              ),
                            ],
                          ),
                        ),

                        // ================= CLOSE BUTTON (TOP LEFT) =================
                        Positioned(
                          top: 16,
                          left: 16,
                          child: Obx(() {
                            if (controller.isPrintingQr.value) {
                              return const SizedBox.shrink();
                            }

                            return Material(
                              color: AppColors.white,
                              shape: const CircleBorder(),
                              elevation: 6,
                              child: InkWell(
                                customBorder: const CircleBorder(),
                                onTap: () => Get.back(),
                                child: const Padding(
                                  padding: EdgeInsets.all(10),
                                  child: Icon(
                                    Icons.close,
                                    size: 24,
                                    color: AppColors.primary,
                                  ),
                                ),
                              ),
                            );
                          }),
                        ),

                        // ================= DOWNLOAD ICON (TOP RIGHT) =================
                        Positioned(
                          top: 16,
                          right: 16,
                          child: Obx(() {
                            if (controller.isPrintingQr.value) {
                              return const SizedBox
                                  .shrink(); // ❌ capture/print ke time hide
                            }

                            return Material(
                              color: AppColors.white,
                              shape: const CircleBorder(),
                              elevation: 6,
                              child: InkWell(
                                customBorder: const CircleBorder(),
                                onTap: controller.captureAndSaveQr,
                                child: const Padding(
                                  padding: EdgeInsets.all(10),
                                  child: Icon(
                                    Icons.download_rounded,
                                    size: 24,
                                    color: AppColors.primary,
                                  ),
                                ),
                              ),
                            );
                          }),
                        ),
                      ],
                    ),
                  ),
                  verticalSpace20,
                ],
              ),
            ),
          ),
        );
      }),
      barrierDismissible: true, // ✅ Tap outside to close
    );
  }

  Widget _restaurantFallbackAvatar({
    required String? restaurantName,
    required bool isMobile,
  }) {
    final String firstLetter =
        (restaurantName != null && restaurantName.trim().isNotEmpty)
            ? restaurantName.trim()[0].toUpperCase()
            : 'R';

    return Container(
      height: isMobile ? 60 : 80,
      width: isMobile ? 60 : 80,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        gradient: const LinearGradient(
          colors: [
            Color(0xFF3498DB), // Blue
            Color(0xFF9B59B6), // Purple
          ],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.2),
            blurRadius: 10,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      child: Text(
        firstLetter,
        style: TextStyle(
          fontSize: isMobile ? 28 : 36,
          fontWeight: FontWeight.bold,
          color: Colors.white,
          letterSpacing: 1,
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

      final isMobile = Helpers.isMobile;

      return IntrinsicWidth(
        child: Container(
          padding: EdgeInsets.symmetric(
            horizontal: isMobile ? 4 : 12,
            vertical: 6,
          ),
          decoration: BoxDecoration(
            color: OrderStatusX.tableStatusColor(latestTable.status ?? ''),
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
              // Custom builder for selected item to control spacing
              selectedItemBuilder: isMobile
                  ? (BuildContext context) {
                      return controller.statusList.map((status) {
                        return const SizedBox
                            .shrink(); // Hide text on mobile button
                      }).toList();
                    }
                  : (BuildContext context) {
                      return controller.statusList.map((status) {
                        return Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Text(
                              status.capitalizeFirst ?? status,
                              style: f12RegularWhite.copyWith(
                                  fontWeight: FontWeight.w600),
                            ),
                            const SizedBox(width: 2), // Minimal gap
                          ],
                        );
                      }).toList();
                    },
              style: f12RegularWhite.copyWith(fontWeight: FontWeight.w600),
              onChanged: _onStatusChanged,
              items: controller.statusList
                  .map(
                    (status) => DropdownMenuItem(
                      value: status.toLowerCase(),
                      child: SizedBox(
                        width: 150,
                        child: Text(
                          status.capitalizeFirst ?? status,
                          style:
                              f14RegularWhite, // White text on primary background
                          maxLines: 1,
                          overflow: TextOverflow.visible,
                        ),
                      ),
                    ),
                  )
                  .toList(),
            ),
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

    controller.editTable(shouldNavigateBack: false);
  }
}
