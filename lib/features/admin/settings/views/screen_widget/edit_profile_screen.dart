import 'package:flutter_colorpicker/flutter_colorpicker.dart';
import '../../../../../core/helpers/exports.dart';
import '../../../../../core/models/response_model/auth/login_response.dart';
import '../../../menu/views/widgets/image_picker.dart';
import '../../controller/admin_profile_controller.dart';
import '../../widgets/settings_card.dart';

class EditAdminInfoScreen extends GetView<AdminProfileController> {
  const EditAdminInfoScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final authController = Get.find<AuthController>();
    final usernameController = TextEditingController(
      text: authController.user.value?.username ?? '',
    );
    final emailController = TextEditingController(
      text: authController.user.value?.email ?? '',
    );
    final mobileController = TextEditingController(
      text: authController.user.value?.mobile ?? '',
    );

    return AppScaffold(
      backgroundColor: AppColors.white,
      body: Column(
        children: [
          if (Helpers.isDesktop) const AdminHeaderWidget(),
          Expanded(
            child: SingleChildScrollView(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: AnimatedShimmer(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // _buildHeader() removed

                    verticalSpace20,
                    _buildContentCard(
                      authController,
                      usernameController,
                      emailController,
                      mobileController,
                    ),
                    verticalSpace20,
                    _buildActionButtons(
                      context,
                      authController,
                      usernameController,
                      emailController,
                      mobileController,
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  // -------------------- HEADER --------------------

  // Header removed

  // -------------------- CONTENT CARD --------------------

  Widget _buildContentCard(
    AuthController authController,
    TextEditingController usernameController,
    TextEditingController emailController,
    TextEditingController mobileController,
  ) {
    final isDesktop = Helpers.isDesktop;

    return SettingsCard(
        padding: EdgeInsets.all(isDesktop ? 32 : 12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Edit Your Profile',
                style: isDesktop ? f24BoldBlack : f18BoldBlack),
            SizedBox(height: isDesktop ? 30 : 12),
            const Divider(),
            SizedBox(height: isDesktop ? 30 : 12),
            isDesktop
                ? _buildDesktopLayout(
                    authController,
                    usernameController,
                    emailController,
                    mobileController,
                  )
                : _buildMobileLayout(
                    authController,
                    usernameController,
                    emailController,
                    mobileController,
                  ),
          ],
        ));
  }

  Widget _buildDesktopLayout(
    AuthController authController,
    TextEditingController usernameController,
    TextEditingController emailController,
    TextEditingController mobileController,
  ) {
    return LayoutBuilder(
      builder: (context, constraints) {
        // Calculate responsive logo section width
        // Use 30% of available width, but constrain between 200-320px
        final logoWidth = (constraints.maxWidth * 0.3).clamp(200.0, 320.0);

        return Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            SizedBox(
              width: logoWidth,
              child: Column(
                children: [
                  _buildLogoSection(authController),
                  verticalSpace30,
                  _buildQrThemeSelector(),
                ],
              ),
            ),
            horizontalSpace30,
            Expanded(
              child: _buildFormFields(
                usernameController,
                emailController,
                mobileController,
              ),
            ),
          ],
        );
      },
    );
  }

  Widget _buildMobileLayout(
    AuthController authController,
    TextEditingController usernameController,
    TextEditingController emailController,
    TextEditingController mobileController,
  ) {
    return Column(
      children: [
        _buildLogoSection(authController),
        verticalSpace20,
        _buildQrThemeSelector(),
        verticalSpace30,
        _buildFormFields(
          usernameController,
          emailController,
          mobileController,
        ),
      ],
    );
  }

  Widget _buildLogoSection(AuthController authController) {
    return LayoutBuilder(
      builder: (context, constraints) {
        // Calculate responsive avatar size based on available width
        // Scale radius from 30px (min) to 50px (max) based on container width
        final avatarRadius = (constraints.maxWidth * 0.15).clamp(30.0, 50.0);
        final fontSize = avatarRadius * 0.9; // Font size proportional to radius
        final cameraIconSize = (avatarRadius * 0.35).clamp(14.0, 20.0);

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
            SizedBox(height: Helpers.isDesktop ? 12 : 8),
            Text(
              'Tap to change logo',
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
        // Calculate responsive button size based on available width
        final buttonSize = (constraints.maxWidth * 0.18).clamp(35.0, 55.0);
        final iconSize = (buttonSize * 0.45).clamp(16.0, 26.0);
        final borderWidth = (buttonSize * 0.05).clamp(2.0, 3.0);

        return Column(
          children: [
            Text(
              'Table QR Theme',
              style: f14BoldBlack.copyWith(
                fontSize: (buttonSize * 0.25).clamp(11.0, 14.0),
                color: Colors.grey,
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
        );
      },
    );
  }

  void _showColorPickerDialog(BuildContext context) {
    Color pickerColor = controller.customQrColor.value;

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
              const Text(
                'Pick a custom color',
                style: f20BoldBlack,
                textAlign: TextAlign.center,
              ),

              verticalSpace20,

              // Color Picker
              SingleChildScrollView(
                child: ColorPicker(
                  pickerColor: pickerColor,
                  onColorChanged: (color) {
                    pickerColor = color;
                  },
                  labelTypes: const [],
                  pickerAreaHeightPercent: 0.7,
                  enableAlpha: false,
                  displayThumbColor: true,
                  colorPickerWidth: 250,
                  portraitOnly: true, // Force portrait to stack sliders below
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
                      child: const Text(AppStrings.cancel, style: f14BoldBlack),
                    ),
                  ),
                  horizontalSpace12,
                  Expanded(
                    child: ElevatedButton(
                      onPressed: () {
                        controller.setCustomQrColor(pickerColor);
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
                      child: const Text('Select', style: f14BoldWhite),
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

  Widget _buildFormFields(
    TextEditingController usernameController,
    TextEditingController emailController,
    TextEditingController mobileController,
  ) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final availableWidth = constraints.maxWidth;
        // Use column layout for smaller screens
        final useColumnLayout = availableWidth < 600;

        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            if (Helpers.isDesktop && !useColumnLayout)
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(
                    child: AppTextField(
                      titleText: 'Restaurant Name',
                      hintText: 'Enter restaurant name',
                      textEditingController: usernameController,
                      prefixIcon: Icons.restaurant,
                    ),
                  ),
                  horizontalSpace20,
                  Expanded(
                    child: AppTextField(
                      titleText: AppStrings.email,
                      hintText: AppStrings.enterEmail,
                      textEditingController: emailController,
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
                  titleText: 'Restaurant Name',
                  hintText: 'Enter restaurant name',
                  textEditingController: usernameController,
                  prefixIcon: Icons.restaurant,
                ),
              ),
              const SizedBox(height: 12),
              ConstrainedBox(
                constraints: BoxConstraints(maxWidth: availableWidth),
                child: AppTextField(
                  titleText: AppStrings.email,
                  hintText: AppStrings.enterEmail,
                  textEditingController: emailController,
                  prefixIcon: Icons.email,
                  keyboardType: TextInputType.emailAddress,
                ),
              ),
            ],
            const SizedBox(height: 12),
            ConstrainedBox(
              constraints: BoxConstraints(maxWidth: availableWidth),
              child: AppTextField(
                titleText: AppStrings.mobileNumber,
                hintText: AppStrings.enterMobileNumber,
                textEditingController: mobileController,
                prefixIcon: Icons.phone,
                keyboardType: TextInputType.phone,
              ),
            ),
          ],
        );
      },
    );
  }

  Widget _buildActionButtons(
    BuildContext context,
    AuthController authController,
    TextEditingController usernameController,
    TextEditingController emailController,
    TextEditingController mobileController,
  ) {
    final isDesktop = Helpers.isDesktop;

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 0),
      child: Row(
        mainAxisAlignment:
            isDesktop ? MainAxisAlignment.end : MainAxisAlignment.center,
        children: [
          if (isDesktop)
            OutlinedActionButton(
              height: 50,
              label: AppStrings.cancel,
              onPressed: () {
                usernameController.dispose();
                emailController.dispose();
                mobileController.dispose();
                Get.back();
              },
            ),
          if (isDesktop) horizontalSpace12,
          if (isDesktop)
            PrimaryButton(
              width: 200,
              onPressed: () {
                // Validate fields
                if (usernameController.text.trim().isEmpty) {
                  Helpers.showSnackBar('Please enter restaurant name');
                  return;
                }
                if (emailController.text.trim().isEmpty) {
                  Helpers.showSnackBar('Please enter email');
                  return;
                }
                if (mobileController.text.trim().isEmpty) {
                  Helpers.showSnackBar('Please enter mobile number');
                  return;
                }

                // Update user data in AuthController
                final currentUser = authController.user.value;
                if (currentUser != null) {
                  authController.user.value = User(
                    id: currentUser.id,
                    username: usernameController.text.trim(),
                    email: emailController.text.trim(),
                    mobile: mobileController.text.trim(),
                    role: currentUser.role,
                    createdAt: currentUser.createdAt,
                    updatedAt: DateTime.now(),
                  );
                }

                usernameController.dispose();
                emailController.dispose();
                mobileController.dispose();
                Get.back();
                Helpers.showSnackBar(AppStrings.yourDataSavedSuccessfully);
              },
              text: AppStrings.save,
            )
          else
            Expanded(
              child: PrimaryButton(
                onPressed: () {
                  // Validate fields
                  if (usernameController.text.trim().isEmpty) {
                    Helpers.showSnackBar('Please enter restaurant name');
                    return;
                  }
                  if (emailController.text.trim().isEmpty) {
                    Helpers.showSnackBar('Please enter email');
                    return;
                  }
                  if (mobileController.text.trim().isEmpty) {
                    Helpers.showSnackBar('Please enter mobile number');
                    return;
                  }

                  // Update user data in AuthController
                  final currentUser = authController.user.value;
                  if (currentUser != null) {
                    authController.user.value = User(
                      id: currentUser.id,
                      username: usernameController.text.trim(),
                      email: emailController.text.trim(),
                      mobile: mobileController.text.trim(),
                      role: currentUser.role,
                      createdAt: currentUser.createdAt,
                      updatedAt: DateTime.now(),
                    );
                  }

                  usernameController.dispose();
                  emailController.dispose();
                  mobileController.dispose();
                  Get.back();
                  Helpers.showSnackBar(AppStrings.yourDataSavedSuccessfully);
                },
                text: AppStrings.save,
              ),
            ),
        ],
      ),
    );
  }

  // -------------------- LOGO UPLOAD DIALOG --------------------

  void _showLogoUploadDialog() {
    controller.selectedLogo.clear();

    Get.dialog(
      Dialog(
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(24),
        ),
        child: Container(
          constraints: BoxConstraints(
            maxWidth: Helpers.isDesktop ? 500 : double.infinity,
            maxHeight: Helpers.isDesktop ? 600 : 500,
          ),
          padding: const EdgeInsets.all(28),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(24),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(0.1),
                blurRadius: 20,
                offset: const Offset(0, 10),
              ),
            ],
          ),
          child: GetBuilder<AdminProfileController>(
            init: controller,
            builder: (ctrl) => Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          colors: [
                            AppColors.primary,
                            AppColors.primary.withOpacity(0.8),
                          ],
                          begin: Alignment.topLeft,
                          end: Alignment.bottomRight,
                        ),
                        borderRadius: BorderRadius.circular(12),
                        boxShadow: [
                          BoxShadow(
                            color: AppColors.primary.withOpacity(0.3),
                            blurRadius: 8,
                            offset: const Offset(0, 4),
                          ),
                        ],
                      ),
                      child: const Icon(
                        Icons.account_circle,
                        color: AppColors.white,
                        size: 28,
                      ),
                    ),
                    horizontalSpace16,
                    const Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text('Update Profile Logo', style: f20BoldBlack),
                        ],
                      ),
                    ),
                    IconButton(
                      onPressed: () => Get.back(),
                      icon: const Icon(Icons.close),
                      color: AppColors.grey600,
                      splashRadius: 20,
                    ),
                  ],
                ),
                verticalSpace25,
                const Divider(height: 1),
                verticalSpace25,

                // Image Picker
                Flexible(
                  child: SingleChildScrollView(
                    child: Obx(() => CustomImagePicker(
                          existingImageUrls: controller.logoUrl.value.isNotEmpty
                              ? [controller.logoUrl.value]
                              : [],
                          selectedImages: controller.selectedLogo,
                          onImagesChanged: (newImages) {
                            controller.selectedLogo.value = newImages;
                            controller.update();
                          },
                          title: 'Profile Logo',
                          pickerHeight: 50,
                          isSingleSelection: true,
                        )),
                  ),
                ),

                verticalSpace25,
                const Divider(height: 1),
                verticalSpace20,

                // Action Buttons
                Row(
                  children: [
                    Expanded(
                      flex: 1,
                      child: OutlinedActionButton(
                        height: 50,
                        label: AppStrings.cancel,
                        onPressed: () => Get.back(),
                      ),
                    ),
                    horizontalSpace12,
                    Expanded(
                      flex: 2,
                      child: PrimaryButton(
                        onPressed: () async {
                          await controller.uploadLogo();
                        },
                        text: "Save Logo",
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
