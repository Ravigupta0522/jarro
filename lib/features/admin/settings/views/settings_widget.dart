import 'package:vfoods/core/helpers/exports.dart';
import 'package:vfoods/features/admin/settings/controller/admin_profile_controller.dart';
import 'package:vfoods/features/admin/feedback/controller/admin_feedback_controller.dart';
import 'package:vfoods/features/admin/settings/widgets/cover_banner_widget.dart';
import 'package:vfoods/features/admin/settings/widgets/profile_info_card_widget.dart';
import 'package:vfoods/features/admin/settings/widgets/action_cards_widget.dart';

class AdminSetting extends GetView<AdminProfileController> {
  AdminSetting({super.key});
  final AuthController authController = Get.put(AuthController());
  final AdminFeedbackController feedbackController =
      Get.put(AdminFeedbackController());

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.white,
      body: Obx(() {
        if (authController.loading.value) {
          return const Center(child: CircularProgressIndicator());
        }

        final user = authController.user.value;
        final plan = authController.subscriptionUser.value;
        if (user == null) {
          return const Center(child: Text(AppStrings.noUserFound));
        }

        return Column(
          children: [
            if (Helpers.isDesktop)
              const AdminHeaderWidget(
                showBackButton: false,
              ),
            Expanded(
              child: SingleChildScrollView(
                child: Column(
                  children: [
                    // Cover Banner with Profile
                    CoverBannerWidget(user: user),

                    // Main Content
                    Padding(
                      padding: EdgeInsets.symmetric(
                        horizontal: Helpers.isDesktop ? 40 : 16,
                        vertical: 20,
                      ),
                      child: LayoutBuilder(
                        builder: (context, constraints) {
                          bool isWideScreen = constraints.maxWidth > 1000;

                          if (isWideScreen) {
                            // Two column layout for desktop
                            return Row(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Expanded(
                                  flex: 2,
                                  child: ProfileInformationWidgets(
                                    user: user,
                                    plan: plan,
                                  ),
                                ),
                                horizontalSpace20,
                                const Expanded(
                                  flex: 3,
                                  child: ActionCardsWidget(),
                                ),
                              ],
                            );
                          } else {
                            // Single column layout for mobile
                            return Column(
                              children: [
                                ProfileInformationWidgets(
                                  user: user,
                                  plan: plan,
                                ),
                                const SizedBox(height: 16),
                                const ActionCardsWidget(),
                              ],
                            );
                          }
                        },
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        );
      }),
    );
  }
}
