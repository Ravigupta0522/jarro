import 'package:vfoods/core/helpers/exports.dart';
import 'package:vfoods/features/admin/settings/views/screen_widget/admin_info_widgets.dart';
import 'package:vfoods/features/admin/settings/views/screen_widget/customer_support.dart';
import 'package:vfoods/features/admin/settings/views/screen_widget/qr_uplode_widget.dart';
import 'package:vfoods/features/admin/settings/views/screen_widget/operating_hours_widget.dart';
import 'package:vfoods/features/admin/settings/widgets/language_selection_dialog.dart';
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
          mainAxisSpacing: isMobile ? 12 : 20,
          crossAxisSpacing: isMobile ? 12 : 20,
          childAspectRatio: isMobile ? 2.5 : 2.5,
          children: [
            isMobile
                ? MobileSettingsActionCard(
                    icon: Icons.qr_code_2_rounded,
                    title: AppStrings.uploadQrAndUpiId,
                    description: AppStrings.managePaymentQrCodes,
                    gradient: const LinearGradient(
                      colors: [AppColors.primary, AppColors.darkBlue],
                    ),
                    onTap: () => Get.to(() => const QrUploadWidget()),
                  )
                : SettingsActionCard(
                    icon: Icons.qr_code_2_rounded,
                    title: AppStrings.uploadQrAndUpiId,
                    description: AppStrings.managePaymentQrCodes,
                    gradient: const LinearGradient(
                      colors: [AppColors.primary, AppColors.darkBlue],
                    ),
                    onTap: () => Get.to(() => const QrUploadWidget()),
                  ),
            isMobile
                ? MobileSettingsActionCard(
                    icon: Icons.support_agent_rounded,
                    title: AppStrings.customerSupport,
                    description: AppStrings.getHelpAndSupport,
                    gradient: const LinearGradient(
                      colors: [AppColors.green, AppColors.successGreen],
                    ),
                    onTap: () => Get.to(() => const AdminSupportScreen()),
                  )
                : SettingsActionCard(
                    icon: Icons.support_agent_rounded,
                    title: AppStrings.customerSupport,
                    description: AppStrings.getHelpAndSupport,
                    gradient: const LinearGradient(
                      colors: [AppColors.green, AppColors.successGreen],
                    ),
                    onTap: () => Get.to(() => const AdminSupportScreen()),
                  ),
            isMobile
                ? MobileSettingsActionCard(
                    icon: Icons.person_rounded,
                    title: AppStrings.userDetails,
                    description: AppStrings.viewAndEditProfile,
                    gradient: const LinearGradient(
                      colors: [AppColors.accentOrange, AppColors.orange],
                    ),
                    onTap: () => Get.to(() => const AdminInfoWidget()),
                  )
                : SettingsActionCard(
                    icon: Icons.person_rounded,
                    title: AppStrings.userDetails,
                    description: AppStrings.viewAndEditProfile,
                    gradient: const LinearGradient(
                      colors: [AppColors.accentOrange, AppColors.orange],
                    ),
                    onTap: () => Get.to(() => const AdminInfoWidget()),
                  ),
            isMobile
                ? MobileSettingsActionCard(
                    icon: Icons.access_time_rounded,
                    title: AppStrings.operatingHours,
                    description: AppStrings.setBusinessHoursAndLogo,
                    gradient: const LinearGradient(
                      colors: [AppColors.accentPurple, AppColors.purple],
                    ),
                    onTap: () => Get.to(() => const OperatingHoursWidget()),
                  )
                : SettingsActionCard(
                    icon: Icons.access_time_rounded,
                    title: AppStrings.operatingHours,
                    description: AppStrings.setBusinessHoursAndLogo,
                    gradient: const LinearGradient(
                      colors: [AppColors.accentPurple, AppColors.purple],
                    ),
                    onTap: () => Get.to(() => const OperatingHoursWidget()),
                  ),
            isMobile
                ? MobileSettingsActionCard(
                    icon: Icons.translate_rounded,
                    title: AppStrings.language,
                    description: AppStrings.changeAppLanguage,
                    gradient: const LinearGradient(
                      colors: [Color(0xFF2196F3), Color(0xFF1976D2)],
                    ),
                    onTap: () => showDialog(
                      context: context,
                      builder: (context) => const LanguageSelectionDialog(),
                    ),
                  )
                : SettingsActionCard(
                    icon: Icons.translate_rounded,
                    title: AppStrings.language,
                    description: AppStrings.changeAppLanguage,
                    gradient: const LinearGradient(
                      colors: [Color(0xFF2196F3), Color(0xFF1976D2)],
                    ),
                    onTap: () => showDialog(
                      context: context,
                      builder: (context) => const LanguageSelectionDialog(),
                    ),
                  ),
          ],
        );
      },
    );
  }
}
