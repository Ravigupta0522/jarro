import 'package:vfoods/core/helpers/exports.dart';
import 'package:vfoods/core/models/response_model/auth/login_response.dart';
import 'package:vfoods/features/admin/menu/views/widgets/image_picker.dart';
import 'package:vfoods/features/admin/settings/controller/admin_profile_controller.dart';

class AdminInfoWidget extends StatelessWidget {
  const AdminInfoWidget({super.key});

  @override
  Widget build(BuildContext context) {
    Get.put(AdminProfileController());
    final authController = Get.find<AuthController>();

    return AppScaffold(
      backgroundColor: AppColors.white,
      body: Obx(() {
        if (authController.loading.value) {
          return const Center(child: CircularProgressIndicator());
        }

        final user = authController.user.value;
        final subscription = authController.subscriptionUser.value;

        if (user == null) {
          return const Center(child: Text(AppStrings.noUserFound));
        }

        return Column(
          children: [
            if (Helpers.isDesktop) const AdminHeaderWidget(),
            Expanded(
              child: SingleChildScrollView(
                padding: EdgeInsets.all(Helpers.isDesktop ? 40 : 16),
                child: LayoutBuilder(
                  builder: (context, constraints) {
                    // Mobile Layout
                    if (constraints.maxWidth < 900) {
                      return Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          _buildUserCard(user, context),
                          verticalSpace20,
                          if (subscription != null)
                            _buildSubscriptionCard(subscription),
                        ],
                      );
                    }

                    // Desktop Layout
                    return Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Expanded(child: _buildUserCard(user, context)),
                        if (subscription != null) ...[
                          horizontalSpace30,
                          Expanded(child: _buildSubscriptionCard(subscription)),
                        ],
                      ],
                    );
                  },
                ),
              ),
            ),
          ],
        );
      }),
    );
  }

  // User Profile Card
  Widget _buildUserCard(User user, BuildContext context) {
    final authController = Get.find<AuthController>();
    return Container(
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: AppColors.white,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 15,
            offset: const Offset(0, 5),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Header
          Row(
            children: [
              GestureDetector(
                onTap: () => _showProfilePictureDialog(context),
                child: Stack(
                  children: [
                    Container(
                      padding: const EdgeInsets.all(4),
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        border: Border.all(color: AppColors.primary, width: 2),
                      ),
                      child: Obx(() {
                        final logoUrl =
                            authController.restaurant.value?.logoUrl;
                        if (logoUrl != null && logoUrl.isNotEmpty) {
                          // Check if URL already has base URL (starts with http/https)
                          final imageUrl = logoUrl.startsWith('http')
                              ? logoUrl
                              : '${AppConstants.baseUrl}/$logoUrl';
                          return CircleAvatar(
                            radius: 40,
                            backgroundColor: AppColors.grey200,
                            backgroundImage: NetworkImage(imageUrl),
                          );
                        }
                        return CircleAvatar(
                          radius: 40,
                          backgroundColor: AppColors.grey200,
                          child: Text(
                            user.username?.isNotEmpty == true
                                ? user.username![0].toUpperCase()
                                : '',
                            style: const TextStyle(
                              fontSize: 32,
                              fontWeight: FontWeight.bold,
                              color: AppColors.primary,
                            ),
                          ),
                        );
                      }),
                    ),
                    Positioned(
                      bottom: 0,
                      right: 0,
                      child: Container(
                        padding: const EdgeInsets.all(6),
                        decoration: BoxDecoration(
                          gradient: LinearGradient(
                            colors: [
                              AppColors.primary,
                              AppColors.primary.withOpacity(0.8),
                            ],
                            begin: Alignment.topLeft,
                            end: Alignment.bottomRight,
                          ),
                          shape: BoxShape.circle,
                          border: Border.all(color: AppColors.white, width: 2),
                          boxShadow: [
                            BoxShadow(
                              color: AppColors.primary.withOpacity(0.4),
                              blurRadius: 8,
                              offset: const Offset(0, 2),
                            ),
                          ],
                        ),
                        child: const Icon(
                          Icons.edit,
                          color: AppColors.white,
                          size: 14,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              horizontalSpace20,
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      user.username?.toUpperCase() ?? 'N/A',
                      style: f20BoldBlack,
                    ),
                    verticalSpace4,
                    Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 10, vertical: 4),
                      decoration: BoxDecoration(
                        color: AppColors.primary.withOpacity(0.1),
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Text(
                        user.role?.toUpperCase() ?? 'N/A',
                        style: f12BoldPrimary,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const Divider(height: 40),

          // Details
          const Text('Contact Information', style: f16BoldBlack),
          verticalSpace16,
          _buildInfoTile(
            Icons.email_rounded,
            'Email Address',
            user.email ?? 'N/A',
          ),
          verticalSpace16,
          _buildInfoTile(
            Icons.phone_rounded,
            'Mobile Number',
            user.mobile ?? 'N/A',
          ),
          verticalSpace16,

          const Divider(height: 40),

          // Dates
          Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text('Joined On', style: f12RegularGrey),
                    verticalSpace4,
                    Text(Helpers.format(user.createdAt), style: f14BoldBlack),
                  ],
                ),
              ),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text('Last Updated', style: f12RegularGrey),
                    verticalSpace4,
                    Text(Helpers.format(user.updatedAt), style: f14BoldBlack),
                  ],
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  // Subscription Card
  Widget _buildSubscriptionCard(Subscription subscription) {
    return Container(
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: AppColors.white,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: AppColors.black.withOpacity(0.05),
            blurRadius: 15,
            offset: const Offset(0, 5),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text('Subscription', style: f20BoldBlack),
              Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                decoration: BoxDecoration(
                  color: AppColors.green.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(color: AppColors.green),
                ),
                child: Text(
                  subscription.status?.toUpperCase() ?? 'ACTIVE',
                  style: f12BoldGreen,
                ),
              ),
            ],
          ),
          verticalSpace4,
          const Text('Current plan details', style: f14RegularGrey),
          const Divider(height: 40),
          _buildInfoTile(
            Icons.workspace_premium_rounded,
            'Plan Type',
            subscription.type?.toUpperCase() ?? 'N/A',
            isHighlighted: true,
          ),
          verticalSpace20,
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: AppColors.grey100,
              borderRadius: BorderRadius.circular(12),
            ),
            child: Row(
              children: [
                const Icon(Icons.calendar_today_rounded,
                    color: AppColors.grey600, size: 20),
                horizontalSpace16,
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text('Expiry Date', style: f12RegularGrey),
                    verticalSpace4,
                    Text(
                      Helpers.format(subscription.endDate),
                      style: f14BoldBlack,
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  // Reusable Info Tile
  Widget _buildInfoTile(IconData icon, String label, String value,
      {bool isHighlighted = false}) {
    return Row(
      children: [
        Container(
          padding: const EdgeInsets.all(10),
          decoration: BoxDecoration(
            color: isHighlighted
                ? AppColors.primary.withOpacity(0.1)
                : AppColors.grey100,
            borderRadius: BorderRadius.circular(10),
          ),
          child: Icon(
            icon,
            color: isHighlighted ? AppColors.primary : AppColors.grey600,
            size: 22,
          ),
        ),
        horizontalSpace16,
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(label, style: f12RegularGrey),
              verticalSpace3,
              Text(value, style: f16BoldBlack),
            ],
          ),
        ),
      ],
    );
  }

  void _showProfilePictureDialog(BuildContext context) {
    final controller = Get.find<AdminProfileController>();

    // Reset selected images when opening dialog
    controller.selectedLogo.clear();

    showDialog(
      context: context,
      builder: (dialogContext) => Dialog(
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
                      onPressed: () => Navigator.pop(dialogContext),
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
                          label: "Cancel",
                          onPressed: () => Navigator.pop(dialogContext)),
                    ),
                    horizontalSpace12,
                    Expanded(
                        flex: 2,
                        child: PrimaryButton(
                            onPressed: () async {
                              await controller.uploadLogo();
                            },
                            text: "Save Logo")),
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
