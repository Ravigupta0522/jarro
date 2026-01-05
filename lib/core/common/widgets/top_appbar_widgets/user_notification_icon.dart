import 'package:vfoods/core/helpers/exports.dart';
import 'package:vfoods/core/common/widgets/notification_icon_with_badge.dart';
import 'package:vfoods/features/jarro_user/notifications/user_notification_widgets.dart';
import 'package:vfoods/features/notifications/controllers/notification_controller.dart';
import 'package:vfoods/core/common/widgets/top_appbar_widgets/user_appbar.dart';

class UserNotificationIcon extends StatelessWidget {
  const UserNotificationIcon({super.key});

  @override
  Widget build(BuildContext context) {
    return NotificationIconWithBadge(
      onTap: () {
        final savedName = StorageService().userFullName;
        final savedMobile = StorageService().userMobile;

        // Use the same dialog as invoice and place order
        showUserDetailsDialog(
          savedName: savedName,
          savedMobile: savedMobile,
          messageText: ' to receive notifications',
          onConfirm: (name, mobile) {
            // Connect socket with user details
            UserSocketService.instance.ensureConnection(
              mobile: mobile,
              name: name,
            );

            // Navigate to notification screen
            Get.to(
              () => const UserNotificationScreen(),
              binding: BindingsBuilder(() {
                Get.lazyPut<NotificationController>(
                    () => NotificationController());
              }),
            );
          },
        );
      },
      iconColor: AppColors.primary,
    );
  }
}
