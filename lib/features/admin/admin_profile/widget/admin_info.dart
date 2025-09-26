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
              ? 700
              : Helpers.isTablet
                  ? 500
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
                      elevation: 5,
                      shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(16)),
                      child: Padding(
                        padding: const EdgeInsets.all(16),
                        child: Column(
                          children: [
                            Row(
                              children: [
                                CircleAvatar(
                                  radius: 35,
                                  backgroundColor: AppColors.grey600,
                                  child: Text(
                                    user.username?.isNotEmpty == true
                                        ? user.username![0].toUpperCase()
                                        : '',
                                    style: const TextStyle(
                                      fontSize: 30,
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
                              spacing: 20,
                              runSpacing: 10,
                              children: [
                                infoTile(
                                    Icons.email, "Email", user.email ?? ""),
                                infoTile(
                                    Icons.phone, "Mobile", user.mobile ?? ""),
                                infoTile(Icons.person, "Role",
                                    user.role?.toUpperCase() ?? ""),
                                infoTile(Icons.store, "Restaurant ID",
                                    user.restaurantId ?? ""),
                                infoTile(
                                    Icons.calendar_today,
                                    "Created / Updated",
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
                        elevation: 5,
                        shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(16)),
                        child: Padding(
                          padding: const EdgeInsets.all(16),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const Text("Subscription", style: f18BoldBlack),
                              verticalSpace15,
                              Wrap(
                                spacing: 20,
                                runSpacing: 10,
                                children: [
                                  infoTile(Icons.subscriptions, "Type",
                                      subscription.type ?? ""),
                                  infoTile(
                                    Icons.date_range,
                                    "Start / End",
                                    "${Helpers.format(subscription.startDate)} / ${Helpers.format(subscription.endDate)}",
                                  ),
                                  infoTile(Icons.check_circle, "Status",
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

  // Reusable info tile for better responsive layout
  Widget infoTile(IconData icon, String title, String value) {
    return Container(
      width: Helpers.isMobile ? double.infinity : 300,
      padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 12),
      decoration: BoxDecoration(
        color: AppColors.grey100,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        children: [
          Icon(icon, size: 18, color: AppColors.green),
          horizontalSpace5,
          Expanded(
            child: Text(
              "$title: $value",
              style: f14RegularGrey,
              overflow: TextOverflow.ellipsis,
            ),
          ),
        ],
      ),
    );
  }
}
