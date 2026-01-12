import '../../../../../core/helpers/exports.dart';
import '../../../../../core/models/response_model/auth/login_response.dart';
import '../../../menu/views/widgets/image_picker.dart';
import '../../controller/admin_profile_controller.dart';

class EditProfileScreen extends GetView<AdminProfileController> {
  const EditProfileScreen({super.key});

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
                    _buildHeader(),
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

  Widget _buildHeader() {
    return Card(
      elevation: 2,
      color: AppColors.white,
      shadowColor: AppColors.primary.withOpacity(0.1),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: Container(
        padding: EdgeInsets.symmetric(
          vertical: Helpers.isMobile ? 16 : 24,
          horizontal: 24,
        ),
        decoration: BoxDecoration(
          gradient: LinearGradient(
            colors: [
              AppColors.primary.withOpacity(0.1),
              AppColors.primary.withOpacity(0.05),
            ],
          ),
          borderRadius: BorderRadius.circular(12),
        ),
        child: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: AppColors.primary.withOpacity(0.2),
                borderRadius: BorderRadius.circular(10),
              ),
              child: const Icon(
                Icons.edit,
                color: AppColors.primary,
                size: 28,
              ),
            ),
            horizontalSpace16,
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text('Edit Profile Information', style: f20BoldBlack),
                  verticalSpace4,
                  Text(
                    'Update your restaurant profile details',
                    style: f12RegularGrey.copyWith(color: AppColors.grey600),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  // -------------------- CONTENT CARD --------------------

  Widget _buildContentCard(
    AuthController authController,
    TextEditingController usernameController,
    TextEditingController emailController,
    TextEditingController mobileController,
  ) {
    return Card(
      elevation: 1,
      color: AppColors.white,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: Padding(
        padding: EdgeInsets.all(Helpers.isDesktop ? 32 : 20),
        child: Helpers.isDesktop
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
      ),
    );
  }

  Widget _buildDesktopLayout(
    AuthController authController,
    TextEditingController usernameController,
    TextEditingController emailController,
    TextEditingController mobileController,
  ) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Left Side - Logo
        SizedBox(
          width: 280,
          child: _buildLogoSection(authController),
        ),
        horizontalSpace30,
        // Right Side - Form Fields
        Expanded(
          child: _buildFormFields(
            usernameController,
            emailController,
            mobileController,
          ),
        ),
      ],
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
        verticalSpace30,
        _buildFormFields(
          usernameController,
          emailController,
          mobileController,
        ),
      ],
    );
  }

  // -------------------- LOGO SECTION --------------------

  Widget _buildLogoSection(AuthController authController) {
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
                      radius: 70,
                      backgroundColor: AppColors.grey200,
                      backgroundImage: NetworkImage(imageUrl),
                    );
                  }
                  return CircleAvatar(
                    radius: 70,
                    backgroundColor: AppColors.grey200,
                    child: Text(
                      authController.user.value?.username?.isNotEmpty == true
                          ? authController.user.value!.username![0]
                              .toUpperCase()
                          : '',
                      style: const TextStyle(
                        fontSize: 48,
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
                  padding: const EdgeInsets.all(10),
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
                      width: 3,
                    ),
                    boxShadow: [
                      BoxShadow(
                        color: AppColors.primary.withOpacity(0.4),
                        blurRadius: 8,
                        offset: const Offset(0, 2),
                      ),
                    ],
                  ),
                  child: const Icon(
                    Icons.camera_alt,
                    color: AppColors.white,
                    size: 18,
                  ),
                ),
              ),
            ],
          ),
        ),
        verticalSpace12,
        Text(
          'Tap to change logo',
          style: f14RegularBlack.copyWith(
            color: AppColors.primary,
            fontWeight: FontWeight.w500,
          ),
          textAlign: TextAlign.center,
        ),
      ],
    );
  }

  // -------------------- FORM FIELDS --------------------

  Widget _buildFormFields(
    TextEditingController usernameController,
    TextEditingController emailController,
    TextEditingController mobileController,
  ) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Restaurant Name and Email in same row (Desktop only)
        if (Helpers.isDesktop)
          Row(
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
          // Mobile layout - stacked
          AppTextField(
            titleText: 'Restaurant Name',
            hintText: 'Enter restaurant name',
            textEditingController: usernameController,
            prefixIcon: Icons.restaurant,
          ),
          verticalSpace20,
          AppTextField(
            titleText: AppStrings.email,
            hintText: AppStrings.enterEmail,
            textEditingController: emailController,
            prefixIcon: Icons.email,
            keyboardType: TextInputType.emailAddress,
          ),
        ],
        verticalSpace20,
        AppTextField(
          titleText: AppStrings.mobileNumber,
          hintText: AppStrings.enterMobileNumber,
          textEditingController: mobileController,
          prefixIcon: Icons.phone,
          keyboardType: TextInputType.phone,
        ),
      ],
    );
  }

  // -------------------- ACTION BUTTONS --------------------

  Widget _buildActionButtons(
    BuildContext context,
    AuthController authController,
    TextEditingController usernameController,
    TextEditingController emailController,
    TextEditingController mobileController,
  ) {
    return Padding(
      padding: EdgeInsets.symmetric(
        horizontal: Helpers.isDesktop ? 0 : 0,
      ),
      child: Row(
        mainAxisAlignment: Helpers.isDesktop
            ? MainAxisAlignment.end
            : MainAxisAlignment.center,
        children: [
          if (Helpers.isDesktop)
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
          if (Helpers.isDesktop) horizontalSpace12,
          PrimaryButton(
            width: Helpers.isDesktop ? 200 : double.infinity,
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
