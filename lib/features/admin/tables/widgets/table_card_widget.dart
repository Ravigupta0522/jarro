import 'package:flutter_colorpicker/flutter_colorpicker.dart';
import 'package:qr_flutter/qr_flutter.dart';
import 'package:vfoods/core/helpers/exports.dart';
import 'package:vfoods/core/models/response_model/table/table_response.dart';
import 'package:vfoods/features/admin/tables/controller/tables_controller.dart';
import 'package:vfoods/features/admin/settings/controller/admin_profile_controller.dart';

class TableCardWidget extends GetWidget<TablesController> {
  final TableModel table;
  const TableCardWidget({super.key, required this.table});

  @override
  Widget build(BuildContext context) {
    return Obx(() {
      // Get latest table data from controller's list
      final latestTable = controller.tableList.firstWhereOrNull(
            (t) => t.id == table.id,
          ) ??
          table;

      final color = OrderStatusX.tableStatusColor(latestTable.status ?? '');

      return HoverWidget(
        builder: (isHovered) {
          return AnimatedContainer(
            duration: const Duration(milliseconds: 200),
            curve: Curves.easeOut,
            transform: isHovered
                ? (Matrix4.identity()..translate(0.0, -5.0, 0.0))
                : Matrix4.identity(),
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
            decoration: BoxDecoration(
              color: AppColors.white,
              borderRadius: BorderRadius.circular(16),
              border: isHovered ? Border.all(color: color, width: 1.5) : null,
              boxShadow: [
                BoxShadow(
                  color: isHovered ? color.withOpacity(0.1) : Colors.black12,
                  blurRadius: isHovered ? 12 : 4,
                  spreadRadius: isHovered ? 2 : 1,
                  offset: isHovered ? const Offset(0, 8) : const Offset(0, 0),
                ),
              ],
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _buildHeaderSection(latestTable),
                verticalSpace16,
                _buildTableInfoSection(),
                verticalSpace16,
                _buildActionButtons(),
              ],
            ),
          );
        },
      );
    });
  }

  // ---------------- HEADER SECTION ----------------
  Widget _buildHeaderSection(TableModel latestTable) {
    return Row(
      children: [
        _buildTableIcon(latestTable),
        horizontalSpace12,
        Flexible(
          child: Text(
            latestTable.tableNumber!.capitalizeFirstLetter(),
            style: f16BoldBlack,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
        ),
        const Spacer(),
        _buildStatusDropdown(),
      ],
    );
  }

  Widget _buildTableIcon(TableModel latestTable) {
    final color = OrderStatusX.tableStatusColor(latestTable.status ?? '');
    return Container(
      padding: const EdgeInsets.all(8),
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
          _buildInfoRow(Icons.people,
              "${AppStrings.capacity.tr} ${latestTable.capacity}"),
          verticalSpace8,
          _buildInfoRow(
            Icons.location_on,
            "${AppStrings.location.tr} ${(latestTable.location ?? AppStrings.na.tr).capitalizeFirstLetter()}",
          ),
          if (latestTable.pricePerHour != null &&
              latestTable.pricePerHour! > 0) ...[
            verticalSpace8,
            _buildInfoRow(
              Icons.currency_rupee,
              "${AppStrings.rupeeSymbol.tr}${latestTable.pricePerHour}/hr",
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
          HoverWidget(
            onTap: () => controller.onEditTableTap(table),
            builder: (isHovered) => Icon(
              Icons.edit,
              size: isHovered ? 22 : 20,
              weight: 15,
              color: isHovered
                  ? AppColors.primary.withOpacity(0.8)
                  : AppColors.black.withOpacity(0.7),
            ),
          ),
          horizontalSpace8,
          HoverWidget(
            onTap: _showDeleteConfirmation,
            builder: (isHovered) => Icon(
              Icons.delete,
              size: isHovered ? 22 : 20,
              weight: 15,
              color: isHovered
                  ? AppColors.red.withOpacity(0.8)
                  : AppColors.black.withOpacity(0.7),
            ),
          ),
          const SizedBox(width: 8),
          HoverWidget(
            onTap: _showQrCode,
            builder: (isHovered) => Icon(
              Icons.qr_code,
              size: isHovered ? 22 : 20,
              weight: 15,
              color: isHovered
                  ? AppColors.green.withOpacity(0.8)
                  : AppColors.black.withOpacity(0.7),
            ),
          ),
        ],
      ),
    );
  }

  void _showDeleteConfirmation() {
    Get.dialog(
      ConfirmationDialog(
        title: AppStrings.deleteTable.tr,
        message:
            '${AppStrings.areYouSureYouWantToDeleteTable.tr} ${table.tableNumber}?',
        onConfirm: () {
          controller.deleteTable(table);
          Get.back();
        },
      ),
    );
  }

  void _showQrCode() {
    final authController = Get.find<AuthController>();
    // Ensure AdminProfileController is initialized for QR customization
    if (!Get.isRegistered<AdminProfileController>()) {
      Get.put(AdminProfileController());
    }

    // Latest table data
    final latestTable = controller.tableList.firstWhereOrNull(
          (t) => t.id == table.id,
        ) ??
        table;

    final qrData = latestTable.qrCodeUrl ?? AppStrings.noQrCodeUrlAvailable.tr;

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
                          width: isMobile ? Get.width * 0.95 : 380,
                          padding: EdgeInsets.symmetric(
                            vertical: isMobile ? 20 : 24,
                            horizontal: isMobile ? 16 : 20,
                          ),
                          decoration: BoxDecoration(
                            gradient: LinearGradient(
                              colors: Get.find<AdminProfileController>()
                                          .selectedQrThemeIndex
                                          .value ==
                                      999
                                  ? [
                                      Get.find<AdminProfileController>()
                                          .customQrColor
                                          .value,
                                      Get.find<AdminProfileController>()
                                          .customQrColorEnd
                                          .value,
                                    ]
                                  : Get.find<AdminProfileController>()
                                          .qrGradients[
                                      Get.find<AdminProfileController>()
                                          .selectedQrThemeIndex
                                          .value],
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
                                borderRadius: BorderRadius.circular(10),
                                child: (restaurant.logoUrl != null &&
                                        restaurant.logoUrl!.isNotEmpty)
                                    ? Image.network(
                                        '${AppConstants.baseUrl}/${restaurant.logoUrl}',
                                        height: isMobile ? 50 : 60,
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
                              verticalSpace8,

                              // -------- Restaurant Name --------
                              Text(
                                restaurant.name?.toTitleCase ??
                                    AppStrings.restaurant.tr,
                                style: f18BoldWhite.copyWith(
                                  fontSize: isMobile ? 18 : 20,
                                  fontWeight: FontWeight.w600,
                                  letterSpacing: 0.5,
                                ),
                              ),
                              verticalSpace8,

                              // -------- Table Badge --------
                              Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 20,
                                  vertical: 8,
                                ),
                                decoration: BoxDecoration(
                                  color: const Color(0xFF212121),
                                  borderRadius: BorderRadius.circular(10),
                                  border: Border.all(
                                      color: Colors.white.withOpacity(0.2),
                                      width: 1),
                                ),
                                child: Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    Icon(
                                      Icons.table_restaurant,
                                      color: Colors.white,
                                      size: isMobile ? 18 : 20,
                                    ),
                                    const SizedBox(width: 6),
                                    Text(
                                      latestTable.tableNumber ??
                                          AppStrings.table.tr,
                                      style: f18BoldWhite.copyWith(
                                        fontSize: isMobile ? 16 : 18,
                                        fontWeight: FontWeight.bold,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                              verticalSpace12,

                              // -------- QR Code --------
                              Container(
                                padding: const EdgeInsets.all(12),
                                decoration: BoxDecoration(
                                  color: AppColors.white,
                                  borderRadius: BorderRadius.circular(16),
                                  boxShadow: [
                                    BoxShadow(
                                      color: AppColors.black.withOpacity(0.12),
                                      blurRadius: 16,
                                      offset: const Offset(0, 8),
                                    ),
                                  ],
                                ),
                                child: QrImageView(
                                  data: qrData,
                                  version: QrVersions.auto,
                                  size: isMobile ? 180 : 200,
                                  backgroundColor: AppColors.white,
                                ),
                              ),
                              verticalSpace16,

                              // -------- Footer Text --------
                              Text(
                                AppStrings.scanToExperience.tr,
                                style: isMobile ? f16BoldWhite : f18BoldWhite,
                              ),
                              verticalSpace5,
                              Text(
                                AppStrings.scanToExperienceMessage.tr,
                                textAlign: TextAlign.center,
                                style: isMobile
                                    ? f12RegularWhite
                                    : f14RegularWhite,
                              ),
                              verticalSpace12,
                              Text(
                                AppStrings.jarroMessage.tr,
                                style: isMobile ? f12BoldWhite : f14BoldWhite,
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

                        // ================= DOWNLOAD & COLORIZE ICONS (TOP RIGHT) =================
                        Positioned(
                          top: 16,
                          right: 16,
                          child: Obx(() {
                            if (controller.isPrintingQr.value) {
                              return const SizedBox.shrink();
                            }

                            return Row(
                              children: [
                                // Colorize Button
                                Material(
                                  color: AppColors.white,
                                  shape: const CircleBorder(),
                                  elevation: 6,
                                  child: InkWell(
                                    customBorder: const CircleBorder(),
                                    onTap: () =>
                                        _showColorPickerDialog(Get.context!),
                                    child: const Padding(
                                      padding: EdgeInsets.all(10),
                                      child: Icon(
                                        Icons.colorize,
                                        size: 24,
                                        color: AppColors.primary,
                                      ),
                                    ),
                                  ),
                                ),
                                horizontalSpace10,
                                // Download Button
                                Material(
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
                                ),
                              ],
                            );
                          }),
                        ),
                      ],
                    ),
                  ),
                  verticalSpace10,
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
      height: isMobile ? 50 : 60,
      width: isMobile ? 50 : 60,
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
            blurRadius: 8,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Text(
        firstLetter,
        style: TextStyle(
          fontSize: isMobile ? 24 : 28,
          fontWeight: FontWeight.bold,
          color: Colors.white,
          letterSpacing: 1,
        ),
      ),
    );
  }

  void _showColorPickerDialog(BuildContext context) {
    if (!Get.isRegistered<AdminProfileController>()) {
      Get.put(AdminProfileController());
    }
    final adminProfileController = Get.find<AdminProfileController>();

    // Local state for the dialog
    final Rx<Color> startColor =
        Rx<Color>(adminProfileController.customQrColor.value);
    final Rx<Color> endColor =
        Rx<Color>(adminProfileController.customQrColorEnd.value);
    final RxBool isEditingStartColor = true.obs;

    Get.dialog(
      Dialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
        backgroundColor: Colors.transparent,
        elevation: 0,
        child: Container(
          width: 380,
          padding: const EdgeInsets.all(24),
          decoration: BoxDecoration(
            color: AppColors.white,
            borderRadius: BorderRadius.circular(24),
            boxShadow: [
              BoxShadow(
                color: AppColors.black.withOpacity(0.15),
                blurRadius: 20,
                offset: const Offset(0, 10),
              ),
            ],
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              // Title
              Text(
                AppStrings.customGradient.tr,
                style: f20BoldBlack,
                textAlign: TextAlign.center,
              ),

              verticalSpace20,

              // Color Selection Toggles
              Obx(() => Row(
                    children: [
                      Expanded(
                        child: GestureDetector(
                          onTap: () => isEditingStartColor.value = true,
                          child: Container(
                            padding: const EdgeInsets.all(12),
                            decoration: BoxDecoration(
                              color: isEditingStartColor.value
                                  ? AppColors.primary.withOpacity(0.1)
                                  : Colors.transparent,
                              borderRadius: BorderRadius.circular(12),
                              border: Border.all(
                                color: isEditingStartColor.value
                                    ? AppColors.primary
                                    : AppColors.grey.withOpacity(0.3),
                                width: isEditingStartColor.value ? 2 : 1,
                              ),
                            ),
                            child: Column(
                              children: [
                                Text(AppStrings.topColor.tr,
                                    style: f14BoldBlack),
                                verticalSpace8,
                                CircleAvatar(
                                  backgroundColor: startColor.value,
                                  radius: 15,
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                      horizontalSpace12,
                      Expanded(
                        child: GestureDetector(
                          onTap: () => isEditingStartColor.value = false,
                          child: Container(
                            padding: const EdgeInsets.all(12),
                            decoration: BoxDecoration(
                              color: !isEditingStartColor.value
                                  ? AppColors.primary.withOpacity(0.1)
                                  : Colors.transparent,
                              borderRadius: BorderRadius.circular(12),
                              border: Border.all(
                                color: !isEditingStartColor.value
                                    ? AppColors.primary
                                    : AppColors.grey.withOpacity(0.3),
                                width: !isEditingStartColor.value ? 2 : 1,
                              ),
                            ),
                            child: Column(
                              children: [
                                Text(AppStrings.bottomColor.tr,
                                    style: f14BoldBlack),
                                verticalSpace8,
                                CircleAvatar(
                                  backgroundColor: endColor.value,
                                  radius: 15,
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                    ],
                  )),

              verticalSpace20,

              // Color Picker
              Obx(() => ColorPicker(
                    pickerColor: isEditingStartColor.value
                        ? startColor.value
                        : endColor.value,
                    onColorChanged: (color) {
                      if (isEditingStartColor.value) {
                        startColor.value = color;
                      } else {
                        endColor.value = color;
                      }
                    },
                    labelTypes: const [],
                    pickerAreaHeightPercent: 0.45,
                    enableAlpha: false,
                    displayThumbColor: true,
                    colorPickerWidth: 260,
                    portraitOnly: true,
                  )),

              verticalSpace24,

              // Buttons
              Row(
                children: [
                  Expanded(
                    child: OutlinedButton(
                      onPressed: () => Get.back(),
                      style: OutlinedButton.styleFrom(
                        padding: const EdgeInsets.symmetric(vertical: 14),
                        side:
                            BorderSide(color: AppColors.grey.withOpacity(0.3)),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                        foregroundColor: AppColors.black,
                      ),
                      child: Text(AppStrings.cancel.tr, style: f14BoldBlack),
                    ),
                  ),
                  horizontalSpace12,
                  Expanded(
                    child: ElevatedButton(
                      onPressed: () {
                        adminProfileController.setCustomQrColor(
                          startColor.value,
                          endColor.value,
                        );
                        Get.back();
                      },
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppColors.primary,
                        padding: const EdgeInsets.symmetric(vertical: 14),
                        elevation: 0,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                      child: Text(AppStrings.applyGradient.tr,
                          style: f14BoldWhite),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  // ---------------- STATUS DROPDOWN ----------------
  Widget _buildStatusDropdown() {
    return Obx(() {
      final latestTable = controller.tableList.firstWhereOrNull(
            (t) => t.id == table.id,
          ) ??
          table;

      final isMobile = Helpers.isMobile;

      return IntrinsicWidth(
        child: Container(
          padding: EdgeInsets.symmetric(
            horizontal: isMobile ? 4 : 8,
            vertical: 4,
          ),
          decoration: BoxDecoration(
            color: OrderStatusX.tableStatusColor(latestTable.status ?? ''),
            borderRadius: BorderRadius.circular(8),
          ),
          child: DropdownButtonHideUnderline(
            child: DropdownButton<String>(
              value: latestTable.status?.toLowerCase(),
              isDense: true,
              dropdownColor: AppColors.primary,
              icon: const Icon(
                Icons.arrow_drop_down,
                color: AppColors.white,
                size: 18,
              ),
              selectedItemBuilder: isMobile
                  ? (BuildContext context) {
                      return controller.statusList.map((status) {
                        return const SizedBox.shrink();
                      }).toList();
                    }
                  : (BuildContext context) {
                      return controller.statusList.map((status) {
                        return Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Text(
                              status.tr.capitalizeFirst ?? status.tr,
                              style: f12RegularWhite.copyWith(
                                  fontWeight: FontWeight.w600),
                            ),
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
                      child: Text(
                        status.tr.capitalizeFirst ?? status.tr,
                        style: f14RegularWhite,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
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
    final latestTable = controller.tableList.firstWhereOrNull(
          (t) => t.id == table.id,
        ) ??
        table;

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

    // Actually update the table status via API
    controller.editTable(shouldNavigateBack: false);
  }
}
