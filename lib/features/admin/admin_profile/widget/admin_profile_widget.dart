import 'package:vfoods/core/helpers/exports.dart';
import 'package:vfoods/core/models/response_model/auth/login_response.dart';
import 'package:vfoods/features/admin/admin_profile/controller/admin_profile_controller.dart';
import 'package:vfoods/features/admin/dashboard/views/widgets/dashboard_button.dart';

import 'admin_info.dart';
import 'qr_uplode_widget.dart';

class AdminProfileWidget extends GetView<AdminProfileController> {
  AdminProfileWidget({super.key});
  final AuthController authController = Get.put(AuthController());
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Obx(() {
        if (authController.loading.value) {
          return const Center(child: CircularProgressIndicator());
        }

        final user = authController.user.value;
        if (user == null) {
          return const Center(child: Text(AppStrings.noUserFound));
        }

        return Column(
          children: [
            if (Helpers.isDesktop) const AdminHeaderWidget(),
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                child: LayoutBuilder(
                  builder: (context, constraints) {
                    double contentWidth =
                        constraints.maxWidth > 800 ? 600 : double.infinity;

                    return AnimatedShimmer(
                      child: Center(
                        child: Column(
                          children: [
                            SizedBox(
                                width: contentWidth, child: profileCard(user)),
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
                                  children: [
                                    verticalSpace20,
                                    Wrap(
                                      runSpacing: 20,
                                      spacing: 20,
                                      children: [
                                        AnimatedShimmer(
                                          child: DashboardButton(
                                            width: 250,
                                            iconPath: Assets.svg.profile.path,
                                            itemName: "User Details",
                                            itemCount: '',
                                            onTap: () {
                                              Get.to(() =>
                                                  const AdminInfoWidget());
                                            },
                                          ),
                                        ),
                                        DashboardButton(
                                          width: 250,
                                          iconPath: Assets.svg.qrCode.path,
                                          itemCount: '',
                                          itemName: "Qr Code",
                                          onTap: () {
                                            Get.to(
                                                () => const QrUploadWidget());
                                          },
                                        ),
                                        DashboardButton(
                                          width: 250,
                                          iconPath: Assets.svg.setting.path,
                                          itemCount: '',
                                          itemName: "Setting",
                                          onTap: () {},
                                        ),
                                        DashboardButton(
                                          width: 250,
                                          iconPath: Assets.svg.addOrder.path,
                                          itemCount: '',
                                          itemName: "Payment",
                                          onTap: () {},
                                        ),
                                      ],
                                    ),
                                    verticalSpace30,
                                    Center(
                                      child: PrimaryButton(
                                        onPressed: authController.logOut,
                                        text: AppStrings.logout,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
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

  Widget profileCard(User user) {
    SocketService socketService = Get.find<SocketService>();
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 20, horizontal: 16),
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
          Container(
            padding: const EdgeInsets.all(3),
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              border: Border.all(
                color: socketService.isConnected()
                    ? AppColors.green
                    : AppColors.red,
                width: 3,
              ),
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
          verticalSpace5,

          // Email
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Icon(Icons.email, size: 18, color: AppColors.green),
              horizontalSpace5,
              Flexible(
                child: Text(
                  user.email ?? "",
                  style: f14RegularGrey,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
            ],
          ),
          verticalSpace5,

          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Icon(Icons.phone, size: 18, color: AppColors.green),
              horizontalSpace5,
              Flexible(
                child: Text(
                  user.mobile ?? "",
                  style: f14RegularGrey,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
            ],
          ),

          verticalSpace15,
          Text(user.role?.toUpperCase() ?? "", style: f16RegularGrey),
        ],
      ),
    );
  }
}
