import 'package:vfoods/core/helpers/exports.dart';
import 'package:vfoods/features/admin/settings/controller/admin_profile_controller.dart';
import 'package:vfoods/features/admin/settings/settings.dart';

class AppBarProfileIcon extends GetView<AdminSocketService> {
  const AppBarProfileIcon({super.key});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () {
        final dashboardController = Get.find<DashboardController>();

        // Don't navigate if already on Settings screen
        if (dashboardController.selectedScreen() == HomeScreenType.settings) {
          return;
        }

        dashboardController.selectedScreen(HomeScreenType.settings);
        Get.offAll(() => const SettingScreen(),
            binding: BindingsBuilder.put(() => AdminProfileController()));
      },
      child: HoverWidget(
        builder: (isHovered) {
          return AnimatedContainer(
            duration: const Duration(milliseconds: 200),
            transform: isHovered
                ? (Matrix4.identity()..scale(1.1))
                : Matrix4.identity(),
            child: Stack(
              children: [
                const Padding(
                  padding: EdgeInsets.symmetric(horizontal: 10),
                  child: Icon(
                    Icons.person,
                    color: AppColors.primary,
                  ),
                ),
                Positioned(
                  right: 10,
                  top: 0,
                  child: Obx(() => CircleAvatar(
                        radius: 4,
                        backgroundColor: controller.isConnected()
                            ? AppColors.green
                            : AppColors.red,
                      )),
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}
