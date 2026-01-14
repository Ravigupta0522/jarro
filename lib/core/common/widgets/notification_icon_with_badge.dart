import 'package:vfoods/core/helpers/exports.dart';
import 'package:vfoods/features/notifications/controllers/notification_controller.dart';
import 'package:vfoods/features/jarro_user/notifications/user_notification_widgets.dart';

class NotificationIconWithBadge extends StatefulWidget {
  const NotificationIconWithBadge({
    super.key,
    this.onTap,
    this.iconColor,
    this.badgeColor,
    this.iconSize,
    this.enableNavigation = true,
    this.showBadge = true,
  });

  final VoidCallback? onTap;
  final Color? iconColor;
  final Color? badgeColor;
  final double? iconSize;
  final bool enableNavigation;
  final bool showBadge;

  @override
  State<NotificationIconWithBadge> createState() =>
      _NotificationIconWithBadgeState();
}

class _NotificationIconWithBadgeState extends State<NotificationIconWithBadge> {
  late final NotificationController controller;

  @override
  void initState() {
    super.initState();
    // Initialize controller if not already exists
    controller = Get.put(NotificationController(), permanent: true);
    // Fetch notification count when widget is built
    controller.getUnreadNotificationCount();
  }

  void _handleTap() {
    // If navigation is disabled, do nothing
    if (!widget.enableNavigation) return;

    if (widget.onTap != null) {
      widget.onTap!();
    } else {
      // Default action: Open notification screen with binding
      Get.to(
        () => const UserNotificationScreen(),
        binding: BindingsBuilder(() {
          Get.lazyPut<NotificationController>(() => NotificationController());
        }),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return HoverWidget(
      onTap: _handleTap,
      builder: (isHovered) {
        return AnimatedContainer(
          duration: const Duration(milliseconds: 200),
          transform:
              isHovered ? (Matrix4.identity()..scale(1.1)) : Matrix4.identity(),
          padding: const EdgeInsets.symmetric(horizontal: 10),
          child: Stack(
            clipBehavior: Clip.none,
            children: [
              Icon(
                Icons.notifications,
                color: widget.iconColor ?? AppColors.primary,
                size: widget.iconSize ?? 24,
              ),
              // Unread count badge - Color changes based on socket connection
              if (widget.showBadge)
                Obx(() {
                  final count = controller.unreadCount.value;

                  // Get socket connection status
                  bool isConnected = false;
                  if (Get.isRegistered<UserSocketService>()) {
                    final socketService = Get.find<UserSocketService>();
                    isConnected = socketService.isConnected.value;
                  }

                  // Badge color: green if connected, red if disconnected
                  final badgeColor =
                      isConnected ? AppColors.green : AppColors.red;

                  return Positioned(
                    right: -6,
                    top: -6,
                    child: Container(
                      padding: count == 0
                          ? const EdgeInsets.all(4)
                          : const EdgeInsets.all(3),
                      constraints: BoxConstraints(
                        minWidth: count == 0 ? 12 : 18,
                        minHeight: count == 0 ? 12 : 18,
                      ),
                      decoration: BoxDecoration(
                        color: widget.badgeColor ?? badgeColor,
                        borderRadius: BorderRadius.circular(10),
                        border: Border.all(
                          color: AppColors.white,
                          width: 1.5,
                        ),
                      ),
                      child: count == 0
                          ? const SizedBox.shrink() // Empty badge (just a dot)
                          : Center(
                              child: Text(
                                count > 99 ? '99+' : count.toString(),
                                style: const TextStyle(
                                  color: AppColors.white,
                                  fontSize: 10,
                                  fontWeight: FontWeight.bold,
                                  height: 1,
                                ),
                                textAlign: TextAlign.center,
                              ),
                            ),
                    ),
                  );
                }),
            ],
          ),
        );
      },
    );
  }
}
