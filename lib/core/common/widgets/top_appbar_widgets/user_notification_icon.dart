import 'package:vfoods/core/helpers/exports.dart';
import 'package:vfoods/core/common/widgets/notification_icon_with_badge.dart';
import 'package:vfoods/features/notifications/notification_list_screen.dart';

class UserNotificationIcon extends StatelessWidget {
  const UserNotificationIcon({super.key});

  @override
  Widget build(BuildContext context) {
    return NotificationIconWithBadge(
      onTap: () => Get.to(() => const NotificationListScreen()),
      iconColor: AppColors.primary,
    );
  }
}
