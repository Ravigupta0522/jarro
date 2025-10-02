import 'package:vfoods/core/helpers/exports.dart';
import 'package:vfoods/features/jarro_user/jarro_home/widgets/notification_widgets.dart';

class UserNotificationIcon extends GetView<UserSocketService> {
  const UserNotificationIcon({super.key});

  @override
  Widget build(BuildContext context) {
    print(controller.isConnected());
    return GestureDetector(
      onTap: () => Get.to(() => const NotificationScreen()),
      child: Stack(
        children: [
          const Padding(
            padding: EdgeInsets.symmetric(horizontal: 10),
            child: Icon(
              Icons.notifications_none,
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
  }
}
