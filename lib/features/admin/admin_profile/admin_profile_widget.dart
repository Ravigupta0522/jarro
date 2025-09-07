import 'package:vfoods/core/helpers/exports.dart';
import 'package:intl/intl.dart';
import 'package:vfoods/core/models/response_model/auth/login_response.dart';

class AdminProfileWidget extends GetView<AuthController> {
  const AdminProfileWidget({super.key});

  @override
  Widget build(BuildContext context) {
    return AppScaffold(
      body: Obx(() {
        if (controller.loading.value) {
          return const Center(child: CircularProgressIndicator());
        }

        final user = controller.user.value;
        if (user == null) {
          return const Center(child: Text(AppStrings.noUserFound));
        }

        return Stack(
          children: [
            // Gradient Header
            Container(
              height: 120,
              decoration: const BoxDecoration(
                gradient: LinearGradient(
                  colors: [AppColors.green, AppColors.flashGreen],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
                borderRadius:
                    BorderRadius.vertical(bottom: Radius.circular(24)),
              ),
            ),

            // Scrollable Content
            SingleChildScrollView(
              padding: const EdgeInsets.only(
                top: 50,
                left: 16,
                right: 16,
              ),
              child: LayoutBuilder(
                builder: (context, constraints) {
                  double screenWidth = constraints.maxWidth;
                  double contentWidth =
                      screenWidth > 800 ? 600 : double.infinity;
                  final createdAt = user.createdAt != null
                      ? DateFormat('dd MMM yyyy').format(user.createdAt!)
                      : "";

                  return Center(
                    child: Column(
                      children: [
                        SizedBox(
                            width: contentWidth, child: _profileCard(user)),
                        verticalSpace10,
                        SizedBox(
                          width: contentWidth,
                          child: Container(
                            padding: const EdgeInsets.all(16),
                            margin: const EdgeInsets.all(10),
                            decoration: BoxDecoration(
                              color: AppColors.white,
                              borderRadius: BorderRadius.circular(16),
                              boxShadow: [
                                BoxShadow(
                                  color: Colors.black.withOpacity(0.05),
                                  blurRadius: 10,
                                  offset: const Offset(0, 5),
                                ),
                              ],
                            ),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                SizedBox(
                                  width: contentWidth,
                                  child: _infoRow(Icons.email, AppStrings.email,
                                      user.email ?? ""),
                                ),
                                SizedBox(
                                  width: contentWidth,
                                  child: _infoRow(Icons.phone,
                                      AppStrings.mobile, user.mobile ?? ""),
                                ),
                                SizedBox(
                                  width: contentWidth,
                                  child: _infoRow(
                                      Icons.business,
                                      AppStrings.restaurantId,
                                      user.restaurantId ?? ""),
                                ),
                                SizedBox(
                                  width: contentWidth,
                                  child: _infoRow(Icons.calendar_today,
                                      AppStrings.createdAt, createdAt),
                                ),
                                verticalSpace15,
                                const Text(AppStrings.taxes,
                                    style: f18BoldBlack),
                                verticalSpace15,
                                Row(
                                  children: [
                                    const Expanded(
                                      child: AppTextField(
                                          titleText: AppStrings.igst),
                                    ),
                                    horizontalSpace10,
                                    const Expanded(
                                      child: AppTextField(
                                          titleText: AppStrings.sgst),
                                    ),
                                  ],
                                ),
                                verticalSpace30,
                                Center(
                                  child: PrimaryButton(
                                    onPressed: () {
                                      controller.logOut();
                                    },
                                    text: AppStrings.logout,
                                  ),
                                )
                              ],
                            ),
                          ),
                        ),
                      ],
                    ),
                  );
                },
              ),
            ),

            // ✅ Back Button
            Positioned(
              top: MediaQuery.of(context).padding.top + 8,
              left: 16,
              child: GestureDetector(
                onTap: () => Get.back(),
                child: Container(
                  padding: const EdgeInsets.all(6),
                  decoration: BoxDecoration(
                    color: AppColors.white.withOpacity(0.9),
                    shape: BoxShape.circle,
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withOpacity(0.1),
                        blurRadius: 6,
                        offset: const Offset(0, 9),
                      ),
                    ],
                  ),
                  child: const Icon(Icons.arrow_back, color: AppColors.green),
                ),
              ),
            ),
          ],
        );
      }),
    );
  }

  Widget _profileCard(User user) {
    SocketService socketService = Get.find<SocketService>();
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: AppColors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.08),
            blurRadius: 12,
            offset: const Offset(0, 5),
          ),
        ],
      ),
      child: Column(
        children: [
          // Avatar
          Container(
            padding: const EdgeInsets.all(3),
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              border: Border.all(
                  color: socketService.isConnected()
                      ? AppColors.green
                      : AppColors.red,
                  width: 3),
            ),
            child: CircleAvatar(
              radius: 42,
              backgroundColor: AppColors.grey600,
              child: Text(
                user.username?.isNotEmpty == true
                    ? user.username![0].toUpperCase()
                    : '',
                style: const TextStyle(
                  fontSize: 38,
                  fontWeight: FontWeight.bold,
                  color: AppColors.white,
                ),
              ),
            ),
          ),
          verticalSpace15,
          Text("${AppStrings.hello}, ${user.username?.toUpperCase() ?? ''}",
              style: f18BoldBlack),
          Text(user.role?.toUpperCase() ?? "", style: f14RegularGrey),
        ],
      ),
    );
  }

  Widget _infoRow(IconData icon, String title, String value) {
    return Card(
      color: AppColors.white,
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Icon(icon, color: AppColors.green, size: 20),
            horizontalSpace10,
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    "$title:",
                    style: f14BoldBlack,
                  ),
                  const SizedBox(height: 2),
                  Text(
                    value,
                    style: f14RegularBlack,
                    overflow: TextOverflow.visible,
                    softWrap: true,
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  // Widget _taxField(String title) {
  //   return Padding(
  //     padding: const EdgeInsets.only(bottom: 16),
  //     child: TextFormField(
  //       decoration: InputDecoration(
  //         labelText: title,
  //         filled: true,
  //         fillColor: AppColors.grey100,
  //         border: OutlineInputBorder(
  //           borderRadius: BorderRadius.circular(12),
  //         ),
  //       ),
  //     ),
  //   );
  // }
}
