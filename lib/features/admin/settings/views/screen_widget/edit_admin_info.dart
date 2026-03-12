import 'package:flutter_colorpicker/flutter_colorpicker.dart';
import 'package:vfoods/features/admin/settings/widgets/settings_card.dart';
import '../../../../../core/helpers/exports.dart';
import '../../widgets/profile_picture_dialog.dart';
import '../../controller/admin_profile_controller.dart';

class EditAdminInfoScreen extends GetView<AdminProfileController> {
  const EditAdminInfoScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return AppScaffold(
      backgroundColor: AppColors.white,
      body: LayoutBuilder(
        builder: (context, constraints) {
          final isDesktop = Helpers.isDesktop;

          return Column(
            children: [
              if (isDesktop) const AdminHeaderWidget(),
              Expanded(
                child: SingleChildScrollView(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 16, vertical: 20),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      _buildContentCard(isDesktop),
                    ],
                  ),
                ),
              ),
            ],
          );
        },
      ),
    );
  }

  // -------------------- CONTENT CARD --------------------

  Widget _buildContentCard(bool isDesktop) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          AppStrings.editYourProfile.tr,
          style: isDesktop ? f20BoldBlack : f18BoldBlack,
        ),
        isDesktop ? verticalSpace15 : verticalSpace12,
        const Divider(),
        isDesktop ? verticalSpace15 : verticalSpace12,
        isDesktop ? _buildDesktopLayout() : _buildMobileLayout(),
        verticalSpace25,
        // Save button at bottom (desktop only)
        if (isDesktop)
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              _buildSaveButton(width: 250),
            ],
          ),
      ],
    );
  }

  Widget _buildDesktopLayout() {
    return LayoutBuilder(
      builder: (context, constraints) {
        final logoWidth = (constraints.maxWidth * 0.3).clamp(200.0, 320.0);

        return Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            SizedBox(
              width: logoWidth,
              child: Column(
                children: [
                  _buildLogoSection(),
                  verticalSpace20,
                  _buildQrThemeSelector(),
                ],
              ),
            ),
            horizontalSpace12,
            Expanded(
              child: _buildFormFields(),
            ),
          ],
        );
      },
    );
  }

  Widget _buildMobileLayout() {
    return Column(
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            _buildLogoSection(),
            _buildQrThemeSelector(),
          ],
        ),
        verticalSpace15,
        _buildFormFields(),
        verticalSpace20,
        SizedBox(
          width: double.infinity,
          child: _buildSaveButton(),
        ),
      ],
    );
  }

  // -------------------- SAVE BUTTON --------------------

  Widget _buildSaveButton({double? width}) {
    return PrimaryButton(
      width: width,
      onPressed: () => controller.updateRestaurantProfile(),
      text: AppStrings.save.tr,
    );
  }

  // -------------------- LOGO SECTION --------------------

  Widget _buildLogoSection() {
    final authController = Get.find<AuthController>();

    return LayoutBuilder(
      builder: (context, constraints) {
        final avatarRadius = (constraints.maxWidth * 0.18).clamp(40.0, 65.0);
        final fontSize = avatarRadius * 0.9;
        final cameraIconSize = (avatarRadius * 0.35).clamp(14.0, 22.0);

        return Column(
          children: [
            GestureDetector(
              onTap: _showLogoUploadDialog,
              child: Stack(
                children: [
                  Container(
                    padding: const EdgeInsets.all(4),
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      border: Border.all(
                        color: AppColors.primary,
                        width: 3,
                      ),
                      boxShadow: [
                        BoxShadow(
                          color: AppColors.primary.withOpacity(0.2),
                          blurRadius: 12,
                          offset: const Offset(0, 4),
                        ),
                      ],
                    ),
                    child: Obx(() {
                      final logoUrl = authController.restaurant.value?.logoUrl;
                      if (logoUrl != null && logoUrl.isNotEmpty) {
                        final imageUrl = logoUrl.startsWith('http')
                            ? logoUrl
                            : '${AppConstants.baseUrl}/$logoUrl';
                        return CircleAvatar(
                          radius: avatarRadius,
                          backgroundColor: AppColors.grey200,
                          backgroundImage: NetworkImage(imageUrl),
                        );
                      }
                      return CircleAvatar(
                        radius: avatarRadius,
                        backgroundColor: AppColors.grey200,
                        child: Text(
                          authController.user.value?.username?.isNotEmpty ==
                                  true
                              ? authController.user.value!.username![0]
                                  .toUpperCase()
                              : '',
                          style: TextStyle(
                            fontSize: fontSize,
                            fontWeight: FontWeight.bold,
                            color: AppColors.primary,
                          ),
                        ),
                      );
                    }),
                  ),
                  Positioned(
                    bottom: 5,
                    right: 5,
                    child: Container(
                      padding: EdgeInsets.all(cameraIconSize * 0.5),
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          colors: [
                            AppColors.primary,
                            AppColors.primary.withOpacity(0.8),
                          ],
                        ),
                        shape: BoxShape.circle,
                        border: Border.all(
                          color: AppColors.white,
                          width: 2.5,
                        ),
                        boxShadow: [
                          BoxShadow(
                            color: AppColors.primary.withOpacity(0.4),
                            blurRadius: 8,
                            offset: const Offset(0, 2),
                          ),
                        ],
                      ),
                      child: Icon(
                        Icons.camera_alt,
                        color: AppColors.white,
                        size: cameraIconSize,
                      ),
                    ),
                  ),
                ],
              ),
            ),
            Helpers.isDesktop ? verticalSpace12 : verticalSpace8,
            Text(
              AppStrings.tapToChangeLogo.tr,
              style: (Helpers.isDesktop ? f14RegularBlack : f12RegularBlack)
                  .copyWith(
                color: AppColors.primary,
                fontWeight: FontWeight.w500,
              ),
              textAlign: TextAlign.center,
            ),
          ],
        );
      },
    );
  }

  Widget _buildQrThemeSelector() {
    return LayoutBuilder(
      builder: (context, constraints) {
        final buttonSize = (constraints.maxWidth * 0.18).clamp(35.0, 55.0);
        final iconSize = (buttonSize * 0.45).clamp(16.0, 26.0);
        final borderWidth = (buttonSize * 0.05).clamp(2.0, 3.0);

        return SettingsCard(
          child: Column(
            children: [
              Text(
                AppStrings.tableQrTheme.tr,
                style: f14BoldBlack.copyWith(
                  fontSize: (buttonSize * 0.25).clamp(11.0, 14.0),
                  color: AppColors.primary,
                ),
              ),
              SizedBox(height: buttonSize * 0.2),
              Wrap(
                spacing: buttonSize * 0.2,
                runSpacing: buttonSize * 0.2,
                alignment: WrapAlignment.center,
                children: [
                  // Custom Rainbow/Mix Button
                  GestureDetector(
                    onTap: () => _showColorPickerDialog(Get.context!),
                    child: Container(
                      width: buttonSize,
                      height: buttonSize,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        gradient: const SweepGradient(
                          colors: [
                            Colors.red,
                            Colors.orange,
                            Colors.yellow,
                            Colors.green,
                            Colors.blue,
                            Colors.indigo,
                            Colors.purple,
                            Colors.red,
                          ],
                        ),
                        border: Border.all(
                            color: AppColors.primary, width: borderWidth),
                        boxShadow: [
                          BoxShadow(
                            color: Colors.black.withOpacity(0.1),
                            blurRadius: buttonSize * 0.15,
                            offset: Offset(0, buttonSize * 0.08),
                          ),
                        ],
                      ),
                      child: Icon(Icons.colorize,
                          color: Colors.white, size: iconSize),
                    ),
                  ),
                ],
              ),
            ],
          ),
        );
      },
    );
  }

  void _showColorPickerDialog(BuildContext context) {
    // Local state for the dialog
    final Rx<Color> startColor = Rx<Color>(controller.customQrColor.value);
    final Rx<Color> endColor = Rx<Color>(controller.customQrColorEnd.value);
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
              Expanded(
                child: SingleChildScrollView(
                  child: Obx(() => ColorPicker(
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
                        pickerAreaHeightPercent: 0.7,
                        enableAlpha: false,
                        displayThumbColor: true,
                        colorPickerWidth: 250,
                        portraitOnly: true,
                      )),
                ),
              ),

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
                        controller.setCustomQrColor(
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

  Widget _buildFormFields() {
    return LayoutBuilder(
      builder: (context, constraints) {
        final availableWidth = constraints.maxWidth;
        // Use column layout for smaller screens
        final useColumnLayout = availableWidth < 600;

        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              AppStrings.adminInformation.tr,
              style: (Helpers.isDesktop ? f16BoldBlack : f14BoldBlack).copyWith(
                color: AppColors.primary,
              ),
            ),

            verticalSpace12,
            if (Helpers.isDesktop && !useColumnLayout)
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(
                    child: AppTextField(
                      titleText: AppStrings.userName.tr,
                      hintText: AppStrings.enterUserName.tr,
                      textEditingController: controller.usernameCtrl,
                      prefixIcon: Icons.person,
                    ),
                  ),
                  Helpers.isDesktop ? horizontalSpace20 : horizontalSpace10,
                  Expanded(
                    child: AppTextField(
                      titleText: AppStrings.email.tr,
                      hintText: AppStrings.enterEmail.tr,
                      textEditingController: controller.emailCtrl,
                      prefixIcon: Icons.email,
                      keyboardType: TextInputType.emailAddress,
                    ),
                  ),
                ],
              )
            else ...[
              ConstrainedBox(
                constraints: BoxConstraints(maxWidth: availableWidth),
                child: AppTextField(
                  titleText: AppStrings.userName.tr,
                  hintText: AppStrings.enterUserName.tr,
                  textEditingController: controller.usernameCtrl,
                  prefixIcon: Icons.person,
                ),
              ),
              verticalSpace12,
              ConstrainedBox(
                constraints: BoxConstraints(maxWidth: availableWidth),
                child: AppTextField(
                  titleText: AppStrings.email.tr,
                  hintText: AppStrings.enterEmail.tr,
                  textEditingController: controller.emailCtrl,
                  prefixIcon: Icons.email,
                  keyboardType: TextInputType.emailAddress,
                ),
              ),
            ],
            verticalSpace12,
            ConstrainedBox(
              constraints: BoxConstraints(maxWidth: availableWidth),
              child: AppTextField(
                titleText: AppStrings.mobileNumber.tr,
                hintText: AppStrings.enterMobileNumber.tr,
                textEditingController: controller.mobileCtrl,
                prefixIcon: Icons.phone,
                keyboardType: TextInputType.phone,
              ),
            ),

            // Restaurant Information Section
            verticalSpace24,
            Text(
              AppStrings.restaurantInformation.tr,
              style: (Helpers.isDesktop ? f16BoldBlack : f14BoldBlack).copyWith(
                color: AppColors.primary,
              ),
            ),
            verticalSpace12,
            if (Helpers.isDesktop && !useColumnLayout)
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(
                    child: AppTextField(
                      titleText: AppStrings.restaurantName.tr,
                      hintText: AppStrings.enterRestaurantName.tr,
                      textEditingController: controller.restaurantNameCtrl,
                      prefixIcon: Icons.restaurant,
                    ),
                  ),
                  horizontalSpace20,
                  Expanded(
                    child: AppTextField(
                      titleText: AppStrings.restaurantPhone.tr,
                      hintText: AppStrings.enterRestaurantPhone.tr,
                      textEditingController: controller.phoneCtrl,
                      prefixIcon: Icons.phone_in_talk,
                      keyboardType: TextInputType.phone,
                    ),
                  ),
                ],
              )
            else ...[
              ConstrainedBox(
                constraints: BoxConstraints(maxWidth: availableWidth),
                child: AppTextField(
                  titleText: AppStrings.restaurantName.tr,
                  hintText: AppStrings.enterRestaurantName.tr,
                  textEditingController: controller.restaurantNameCtrl,
                  prefixIcon: Icons.restaurant,
                ),
              ),
              verticalSpace12,
              ConstrainedBox(
                constraints: BoxConstraints(maxWidth: availableWidth),
                child: AppTextField(
                  titleText: AppStrings.restaurantPhone.tr,
                  hintText: AppStrings.enterRestaurantPhone.tr,
                  textEditingController: controller.phoneCtrl,
                  prefixIcon: Icons.phone_in_talk,
                  keyboardType: TextInputType.phone,
                ),
              ),
            ],
            const SizedBox(height: 12),
            ConstrainedBox(
              constraints: BoxConstraints(maxWidth: availableWidth),
              child: AppTextField(
                titleText: AppStrings.address.tr,
                hintText: AppStrings.enterRestaurantAddress.tr,
                textEditingController: controller.addressCtrl,
                prefixIcon: Icons.location_on,
                maxLines: 2,
              ),
            ),
            const SizedBox(height: 12),
            if (Helpers.isDesktop && !useColumnLayout)
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(
                    child: AppTextField(
                      titleText: AppStrings.latitude.tr,
                      hintText: AppStrings.enterLatitude.tr,
                      textEditingController: controller.latitudeCtrl,
                      prefixIcon: Icons.my_location,
                      keyboardType:
                          const TextInputType.numberWithOptions(decimal: true),
                    ),
                  ),
                  horizontalSpace20,
                  Expanded(
                    child: AppTextField(
                      titleText: AppStrings.longitude.tr,
                      hintText: AppStrings.enterLongitude.tr,
                      textEditingController: controller.longitudeCtrl,
                      prefixIcon: Icons.my_location,
                      keyboardType:
                          const TextInputType.numberWithOptions(decimal: true),
                    ),
                  ),
                ],
              )
            else ...[
              ConstrainedBox(
                constraints: BoxConstraints(maxWidth: availableWidth),
                child: AppTextField(
                  titleText: AppStrings.latitude.tr,
                  hintText: AppStrings.enterLatitude.tr,
                  textEditingController: controller.latitudeCtrl,
                  prefixIcon: Icons.my_location,
                  keyboardType:
                      const TextInputType.numberWithOptions(decimal: true),
                ),
              ),
              verticalSpace12,
              ConstrainedBox(
                constraints: BoxConstraints(maxWidth: availableWidth),
                child: AppTextField(
                  titleText: AppStrings.longitude.tr,
                  hintText: AppStrings.enterLongitude.tr,
                  textEditingController: controller.longitudeCtrl,
                  prefixIcon: Icons.my_location,
                  keyboardType:
                      const TextInputType.numberWithOptions(decimal: true),
                ),
              ),
            ],
          ],
        );
      },
    );
  }

  // -------------------- LOGO UPLOAD DIALOG --------------------

  void _showLogoUploadDialog() {
    Get.dialog(const ProfilePictureDialog());
  }
}
