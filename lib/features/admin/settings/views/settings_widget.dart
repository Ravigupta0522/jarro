import 'package:vfoods/core/helpers/exports.dart';
import 'package:vfoods/core/models/response_model/auth/login_response.dart';
import 'package:vfoods/features/admin/settings/controller/admin_profile_controller.dart';
import 'package:vfoods/features/admin/dashboard/views/widgets/dashboard_button.dart';
import 'package:vfoods/features/admin/settings/views/widget/customer_support.dart';

import 'widget/admin_info.dart';
import 'widget/qr_uplode_widget.dart';

class SettinsWidget extends GetView<AdminProfileController> {
  SettinsWidget({super.key});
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
                            profileCard(user, contentWidth),
                            buttonCard(contentWidth),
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

  Container buttonCard(double contentWidth) {
    return Container(
      width: contentWidth,
      padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 16),
      margin: const EdgeInsets.all(5),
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
              DashboardButton(
                width: 250,
                iconPath: Assets.svg.qrCode.path,
                itemCount: '',
                itemName: AppStrings.uploadQrAndUpiId,
                onTap: () {
                  Get.to(() => const QrUploadWidget());
                },
              ),
              DashboardButton(
                width: 250,
                iconPath: Assets.svg.customerSupport.path,
                itemCount: '',
                itemName: AppStrings.customerSupport,
                onTap: () {
                  Get.to(() => const AdminSupportScreen());
                },
              ),
              DashboardButton(
                width: 250,
                iconPath: Assets.svg.profile.path,
                itemName: AppStrings.userDetails,
                itemCount: '',
                onTap: () {
                  Get.to(() => const AdminInfoWidget());
                },
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget profileCard(User user, double contentWidth) {
    AdminSocketService socketService = Get.find<AdminSocketService>();
    return Container(
      width: contentWidth,
      padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 16),
      decoration: BoxDecoration(
        color: AppColors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.grey300),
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
                  style: f38BoldWhite),
            ),
          ),
          verticalSpace10,
          Text("${AppStrings.hello}, ${user.username?.toUpperCase() ?? ''}",
              style: f18BoldBlack),
          verticalSpace5,
          Text(user.role?.toUpperCase() ?? "", style: f16RegularGrey),
        ],
      ),
    );
  }
}
