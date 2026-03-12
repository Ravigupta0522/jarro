import 'package:vfoods/core/helpers/exports.dart';
import 'package:vfoods/features/admin/settings/views/screen_widget/admin_info_widgets.dart';
import 'package:vfoods/features/admin/settings/views/screen_widget/customer_support.dart';
import 'package:vfoods/features/admin/settings/views/screen_widget/qr_uplode_widget.dart';
import 'package:vfoods/features/admin/settings/views/screen_widget/operating_hours_widget.dart';
import 'package:vfoods/features/admin/settings/widgets/language_toggle_widget.dart';
import 'package:vfoods/features/admin/settings/widgets/settings_action_card.dart';

class ActionCardsWidget extends StatelessWidget {
  const ActionCardsWidget({super.key});

  @override
  Widget build(BuildContext context) {
    final isMobile = !Helpers.isDesktop;

    return LayoutBuilder(
      builder: (context, constraints) {
        int crossAxisCount = constraints.maxWidth > 600 ? 2 : 2;

        return GridView.count(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          crossAxisCount: crossAxisCount,
          mainAxisSpacing: isMobile ? 5 : 12,
          crossAxisSpacing: isMobile ? 5 : 15,
          childAspectRatio: isMobile ? 1.8 : 2.5,
          children: [
            isMobile
                ? MobileSettingsActionCard(
                    icon: Icons.qr_code_2_rounded,
                    title: AppStrings.uploadQrAndUpiId.tr,
                    description: AppStrings.managePaymentQrCodes.tr,
                    gradient: const LinearGradient(
                      colors: [AppColors.primary, AppColors.darkBlue],
                    ),
                    onTap: () => Get.to(() => const QrUploadWidget()),
                  )
                : SettingsActionCard(
                    icon: Icons.qr_code_2_rounded,
                    title: AppStrings.uploadQrAndUpiId.tr,
                    description: AppStrings.managePaymentQrCodes.tr,
                    gradient: const LinearGradient(
                      colors: [AppColors.primary, AppColors.darkBlue],
                    ),
                    onTap: () => Get.to(() => const QrUploadWidget()),
                  ),
            isMobile
                ? MobileSettingsActionCard(
                    icon: Icons.support_agent_rounded,
                    title: AppStrings.customerSupport.tr,
                    description: AppStrings.getHelpAndSupport.tr,
                    gradient: const LinearGradient(
                      colors: [AppColors.green, AppColors.successGreen],
                    ),
                    onTap: () => Get.to(() => AdminSupportScreen()),
                  )
                : SettingsActionCard(
                    icon: Icons.support_agent_rounded,
                    title: AppStrings.customerSupport.tr,
                    description: AppStrings.getHelpAndSupport.tr,
                    gradient: const LinearGradient(
                      colors: [AppColors.green, AppColors.successGreen],
                    ),
                    onTap: () => Get.to(() => AdminSupportScreen()),
                  ),
            isMobile
                ? MobileSettingsActionCard(
                    icon: Icons.person_rounded,
                    title: AppStrings.userDetails.tr,
                    description: AppStrings.viewAndEditProfile.tr,
                    gradient: const LinearGradient(
                      colors: [AppColors.accentOrange, AppColors.orange],
                    ),
                    onTap: () => Get.to(() => const AdminInfoWidget()),
                  )
                : SettingsActionCard(
                    icon: Icons.person_rounded,
                    title: AppStrings.userDetails.tr,
                    description: AppStrings.viewAndEditProfile.tr,
                    gradient: const LinearGradient(
                      colors: [AppColors.accentOrange, AppColors.orange],
                    ),
                    onTap: () => Get.to(() => const AdminInfoWidget()),
                  ),
            isMobile
                ? MobileSettingsActionCard(
                    icon: Icons.access_time_rounded,
                    title: AppStrings.operatingHours.tr,
                    description: AppStrings.setBusinessHoursAndLogo.tr,
                    gradient: const LinearGradient(
                      colors: [AppColors.accentPurple, AppColors.purple],
                    ),
                    onTap: () => Get.to(() => const OperatingHoursWidget()),
                  )
                : SettingsActionCard(
                    icon: Icons.access_time_rounded,
                    title: AppStrings.operatingHours.tr,
                    description: AppStrings.setBusinessHoursAndLogo.tr,
                    gradient: const LinearGradient(
                      colors: [AppColors.accentPurple, AppColors.purple],
                    ),
                    onTap: () => Get.to(() => const OperatingHoursWidget()),
                  ),
            const LanguageToggleWidget(),
          ],
        );
      },
    );
  }
}
