import 'package:vfoods/core/helpers/exports.dart';
import 'package:vfoods/core/models/response_model/auth/login_response.dart';
import 'package:vfoods/features/admin/settings/widgets/cover_banner_widget.dart';
import 'package:vfoods/features/admin/settings/widgets/profile_info_card_widget.dart';
import 'package:vfoods/features/admin/settings/widgets/action_cards_widget.dart';

class AdminSetting extends StatelessWidget {
  const AdminSetting({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.white,
      body: Obx(() {
        final authController = Get.find<AuthController>();

        if (authController.loading.value) {
          return const Center(child: CircularProgressIndicator());
        }

        final user = authController.user.value;
        final restaurant = authController.restaurant.value;
        final subscription = authController.subscriptionUser.value;
        final paymentSettings = authController.paymentSettings.value;

        if (user == null) {
          return const Center(child: Text(AppStrings.noUserFound));
        }

        final loginResponse = LoginResponse(
          token: StorageService().accessToken,
          user: user,
          restaurant: restaurant,
          subscription: subscription,
          paymentSettings: paymentSettings,
        );

        return LayoutBuilder(builder: (context, constraints) {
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
                      CoverBannerWidget(
                        loginResponse: loginResponse,
                      ),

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
                              return Column(
                                children: [
                                  Row(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Expanded(
                                        flex: 2,
                                        child: ProfileInformationWidgets(
                                          loginResponse: loginResponse,
                                        ),
                                      ),
                                      horizontalSpace20,
                                      const Expanded(
                                        flex: 3,
                                        child: ActionCardsWidget(),
                                      ),
                                    ],
                                  ),
                                ],
                              );
                            } else {
                              // Single column layout for mobile
                              return Column(
                                children: [
                                  ProfileInformationWidgets(
                                    loginResponse: loginResponse,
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
        });
      }),
    );
  }
}
