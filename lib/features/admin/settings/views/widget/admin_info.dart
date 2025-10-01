import 'package:vfoods/core/helpers/exports.dart';

class AdminInfoWidget extends GetView<AuthController> {
  const AdminInfoWidget({super.key});

  @override
  Widget build(BuildContext context) {
    return AppScaffold(
      body: AnimatedShimmer(
        child: Obx(() {
          if (controller.loading.value) {
            return const Center(child: CircularProgressIndicator());
          }

          final user = controller.user.value;
          final subscription = controller.subscriptionUser.value;

          if (user == null) {
            return const Center(child: Text(AppStrings.noUserFound));
          }

          double contentWidth = Helpers.isDesktop
              ? 800
              : Helpers.isTablet
                  ? 600
                  : double.infinity;

          return SingleChildScrollView(
            padding: const EdgeInsets.all(16),
            child: Center(
              child: ConstrainedBox(
                constraints: BoxConstraints(maxWidth: contentWidth),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    // ================= User Info Card =================
                    Card(
                      elevation: 3,
                      shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(16)),
                      child: Padding(
                        padding: const EdgeInsets.all(20),
                        child: Column(
                          children: [
                            Row(
                              children: [
                                CircleAvatar(
                                  radius: 36,
                                  backgroundColor: AppColors.primary,
                                  child: Text(
                                    user.username?.isNotEmpty == true
                                        ? user.username![0].toUpperCase()
                                        : '',
                                    style: const TextStyle(
                                      fontSize: 28,
                                      fontWeight: FontWeight.bold,
                                      color: AppColors.white,
                                    ),
                                  ),
                                ),
                                horizontalSpace15,
                                Expanded(
                                  child: Text(
                                    user.username?.toUpperCase() ?? '',
                                    style: f20BoldBlack,
                                  ),
                                ),
                              ],
                            ),
                            verticalSpace20,
                            Wrap(
                              spacing: 16,
                              runSpacing: 12,
                              children: [
                                infoTile(Icons.email, AppStrings.email,
                                    user.email ?? ""),
                                infoTile(Icons.phone, AppStrings.mobile,
                                    user.mobile ?? ""),
                                infoTile(Icons.person, AppStrings.role,
                                    user.role?.toUpperCase() ?? ""),
                                infoTile(Icons.store, AppStrings.restaurantId,
                                    user.restaurantId ?? ""),
                                infoTile(
                                    Icons.calendar_today,
                                    AppStrings.createdUpdated,
                                    "${Helpers.format(user.createdAt)} / ${Helpers.format(user.updatedAt)}"),
                              ],
                            ),
                          ],
                        ),
                      ),
                    ),

                    verticalSpace20,

                    // ================= Subscription Card =================
                    if (subscription != null)
                      Card(
                        elevation: 3,
                        shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(16)),
                        child: Padding(
                          padding: const EdgeInsets.all(20),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const Text(AppStrings.subscription,
                                  style: f18BoldBlack),
                              verticalSpace15,
                              Wrap(
                                spacing: 16,
                                runSpacing: 12,
                                children: [
                                  infoTile(Icons.subscriptions, AppStrings.type,
                                      subscription.type ?? ""),
                                  infoTile(
                                      Icons.date_range,
                                      AppStrings.startEnd,
                                      "${Helpers.format(subscription.startDate)} / ${Helpers.format(subscription.endDate)}"),
                                  infoTile(
                                      Icons.check_circle,
                                      AppStrings.status,
                                      subscription.status ?? ""),
                                ],
                              ),
                            ],
                          ),
                        ),
                      ),
                  ],
                ),
              ),
            ),
          );
        }),
      ),
    );
  }

  // ================= Reusable Info Tile =================
  Widget infoTile(IconData icon, String title, String value) {
    return Container(
      width: Helpers.isMobile ? double.infinity : 280,
      padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 14),
      decoration: BoxDecoration(
        color: AppColors.grey100,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        children: [
          Icon(icon, size: 20, color: AppColors.primary),
          horizontalSpace8,
          Expanded(
            child: RichText(
              text: TextSpan(
                children: [
                  TextSpan(text: "$title: ", style: f16BoldBlack),
                  TextSpan(text: value, style: f15RegularGrey),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
