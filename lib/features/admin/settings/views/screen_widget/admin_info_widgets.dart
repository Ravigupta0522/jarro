import 'package:vfoods/core/helpers/exports.dart';
import 'package:vfoods/core/models/response_model/auth/login_response.dart';
import 'package:vfoods/features/admin/settings/controller/admin_profile_controller.dart';
import 'package:vfoods/features/admin/settings/views/screen_widget/edit_admin_info.dart';
import 'package:vfoods/features/admin/settings/widgets/profile_picture_dialog.dart';
import 'package:vfoods/features/admin/settings/widgets/settings_card.dart';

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
          return Center(child: Text(AppStrings.noUserFound.tr));
        }

        return LayoutBuilder(builder: (context, constraints) {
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
                            _buildUserCard(context),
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
                          Expanded(child: _buildUserCard(context)),
                          if (subscription != null) ...[
                            horizontalSpace30,
                            Expanded(
                                child: _buildSubscriptionCard(subscription)),
                          ],
                        ],
                      );
                    },
                  ),
                ),
              ),
            ],
          );
        });
      }),
    );
  }

  Widget _buildUserCard(BuildContext context) {
    final authController = Get.find<AuthController>();

    return SettingsCard(
      padding: const EdgeInsets.all(24),
      borderWidth: 0,
      child: Obx(() {
        final user = authController.user.value;
        final logoUrl = authController.restaurant.value?.logoUrl;

        if (user == null) return const SizedBox.shrink();

        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Header
            Row(
              children: [
                GestureDetector(
                  onTap: () => showDialog(
                    context: context,
                    builder: (context) => const ProfilePictureDialog(),
                  ),
                  child: Stack(
                    children: [
                      Container(
                        padding: const EdgeInsets.all(4),
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          border:
                              Border.all(color: AppColors.primary, width: 2),
                        ),
                        child: Builder(builder: (context) {
                          if (logoUrl != null && logoUrl.isNotEmpty) {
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
                            border:
                                Border.all(color: AppColors.white, width: 2),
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
                        user.username?.toUpperCase() ?? AppStrings.na.tr,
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
                          user.role?.toUpperCase() ?? AppStrings.na.tr,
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
            Row(
              children: [
                Text(AppStrings.contactInformation.tr, style: f16BoldBlack),
                const Spacer(),
                RoundedButton(
                  width: 80,
                  height: 30,
                  backgroundColor: AppColors.primary,
                  foregroundColor: AppColors.white,
                  onPressed: () => Get.to(() => const EditAdminInfoScreen()),
                  text: AppStrings.edit.tr,
                ),
              ],
            ),
            verticalSpace16,
            _buildInfoTile(
              Icons.email_rounded,
              AppStrings.emailAddress.tr,
              user.email ?? AppStrings.na.tr,
            ),
            verticalSpace16,
            _buildInfoTile(
              Icons.phone_rounded,
              AppStrings.mobileNumber.tr,
              user.mobile ?? AppStrings.na.tr,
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
                      Text(AppStrings.joinedOn.tr, style: f12RegularGrey),
                      verticalSpace4,
                      Text(Helpers.format(user.createdAt),
                          style: f14BoldBlack),
                    ],
                  ),
                ),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(AppStrings.lastUpdated.tr, style: f12RegularGrey),
                      verticalSpace4,
                      Text(Helpers.format(user.updatedAt),
                          style: f14BoldBlack),
                    ],
                  ),
                ),
              ],
            ),
          ],
        );
      }),
    );
  }

  Widget _buildSubscriptionCard(Subscription subscription) {
    return SettingsCard(
      padding: const EdgeInsets.all(24),
      borderWidth: 0,
      hoverColor: AppColors.green,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(AppStrings.subscription.tr, style: f20BoldBlack),
              Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                decoration: BoxDecoration(
                  color: AppColors.green.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(color: AppColors.green),
                ),
                child: Text(
                  subscription.status?.toUpperCase() ?? AppStrings.activeStatus.tr,
                  style: f12BoldGreen,
                ),
              ),
            ],
          ),
          verticalSpace4,
          Text(AppStrings.currentPlanDetails.tr, style: f14RegularGrey),
          const Divider(height: 40),
          _buildInfoTile(
            Icons.workspace_premium_rounded,
            AppStrings.planType.tr,
            subscription.type?.toUpperCase() ?? AppStrings.na.tr,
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
                    Text(AppStrings.expiryDate.tr, style: f12RegularGrey),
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
}
