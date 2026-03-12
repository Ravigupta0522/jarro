import 'package:vfoods/core/helpers/exports.dart';
import 'package:vfoods/core/models/response_model/auth/login_response.dart';
import 'package:vfoods/features/admin/settings/controller/admin_profile_controller.dart';
import 'package:vfoods/features/admin/settings/views/screen_widget/edit_admin_info.dart';
import 'package:vfoods/features/admin/settings/widgets/settings_card.dart';

class ProfileInformationWidgets extends StatelessWidget {
  final LoginResponse loginResponse;

  const ProfileInformationWidgets({
    super.key,
    required this.loginResponse,
  });

  @override
  Widget build(BuildContext context) {
    final isMobile = !Helpers.isDesktop;
    final authController = Get.find<AuthController>();

    return SettingsCard(
      child: Obx(() {
        final restaurant = authController.restaurant.value;
        final subscription = authController.subscriptionUser.value;

        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  AppStrings.restaurantInformation.tr,
                  style: isMobile ? f18BoldBlack : f20BoldBlack,
                ),
                IconButton(
                  onPressed: () {
                    // Ensure controller is initialized lazily
                    if (!Get.isRegistered<AdminProfileController>()) {
                      Get.lazyPut<AdminProfileController>(
                          () => AdminProfileController());
                    }
                    Get.to(() => const EditAdminInfoScreen());
                  },
                  icon: const Icon(Icons.edit_outlined),
                  color: AppColors.primary,
                  tooltip: AppStrings.editProfile.tr,
                  iconSize: isMobile ? 20 : 24,
                ),
              ],
            ),
            verticalSpace8,
            _buildInfoRow(
              icon: Icons.restaurant,
              label: AppStrings.restaurantName.tr,
              value: restaurant?.name?.capitalizeFirstLetter() ??
                  AppStrings.notAvailable.tr,
            ),
            Divider(height: isMobile ? 12 : 16),
            _buildInfoRow(
              icon: Icons.location_on_rounded,
              label: AppStrings.address.tr,
              value: restaurant?.address?.capitalizeFirstLetter() ??
                  AppStrings.notAvailable.tr,
            ),
            Divider(height: isMobile ? 12 : 16),
            _buildInfoRow(
              icon: Icons.phone_rounded,
              label: AppStrings.restaurantPhone.tr,
              value: restaurant?.phone?.capitalizeFirstLetter() ??
                  AppStrings.notAvailable.tr,
            ),
            Divider(height: isMobile ? 12 : 16),
            _buildInfoRow(
              icon: Icons.calendar_today_rounded,
              label: AppStrings.planEndDate.tr,
              value: Helpers.format(subscription?.endDate ?? DateTime.now()),
            ),
          ],
        );
      }),
    );
  }

  Widget _buildInfoRow({
    required IconData icon,
    required String label,
    required String value,
  }) {
    final isMobile = !Helpers.isDesktop;

    return Row(
      children: [
        Container(
          padding: EdgeInsets.all(isMobile ? 6 : 8),
          decoration: BoxDecoration(
            color: AppColors.primary.withOpacity(0.1),
            borderRadius: BorderRadius.circular(10),
          ),
          child: Icon(
            icon,
            color: AppColors.primary,
            size: isMobile ? 16 : 18,
          ),
        ),
        SizedBox(width: isMobile ? 12 : 16),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                label,
                style: f12SemiboldGrey,
              ),
              const SizedBox(height: 4),
              Text(
                value,
                style: isMobile ? f14BoldBlack : f16BoldBlack,
              ),
            ],
          ),
        ),
      ],
    );
  }
}
