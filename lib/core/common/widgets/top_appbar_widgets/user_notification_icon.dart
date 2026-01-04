import 'package:vfoods/core/helpers/exports.dart';
import 'package:vfoods/core/common/widgets/notification_icon_with_badge.dart';
import 'package:vfoods/features/jarro_user/jarro_home/widgets/notification_widgets.dart';
import 'package:vfoods/features/notifications/controllers/notification_controller.dart';

class UserNotificationIcon extends StatelessWidget {
  const UserNotificationIcon({super.key});

  @override
  Widget build(BuildContext context) {
    return NotificationIconWithBadge(
      onTap: () => Get.to(
        () => const NotificationScreen(),
        binding: BindingsBuilder(() {
          Get.lazyPut<NotificationController>(() => NotificationController());
        }),
      ),
      iconColor: AppColors.primary,
    );
  }
}
