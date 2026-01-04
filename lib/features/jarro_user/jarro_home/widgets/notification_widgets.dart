import 'package:vfoods/core/helpers/exports.dart';
import 'package:vfoods/core/models/response_model/notifications/NotificationHistory.dart';
import 'package:intl/intl.dart';
import 'package:vfoods/features/notifications/controllers/notification_controller.dart';
import 'package:vfoods/core/common/widgets/common_pagination_widget.dart';

class NotificationScreen extends StatefulWidget {
  const NotificationScreen({super.key});

  @override
  State<NotificationScreen> createState() => _NotificationScreenState();
}

class _NotificationScreenState extends State<NotificationScreen> {
  late final NotificationController controller;

  @override
  void initState() {
    super.initState();
    controller = Get.find<NotificationController>();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      controller.refreshAll();
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.white,
      appBar: AppBar(
        title: const Text("Notifications"),
        backgroundColor: AppColors.green,
        foregroundColor: AppColors.white,
        elevation: 1,
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: () => controller.refreshAll(),
          ),
        ],
      ),
      body: Obx(() {
        if (controller.isLoadingHistory.value) {
          return const Center(
            child: CircularProgressIndicator(),
          );
        }

        if (controller.notifications.isEmpty) {
          return Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(
                  Icons.notifications_off_outlined,
                  size: 80,
                  color: AppColors.grey.withOpacity(0.5),
                ),
                verticalSpace20,
                const Text(
                  "No notifications yet",
                  style: f16RegularGrey,
                ),
              ],
            ),
          );
        }

        return Column(
          children: [
            // Notification List
            Expanded(
              child: RefreshIndicator(
                onRefresh: () => controller.refreshAll(),
                child: ListView.separated(
                  padding: const EdgeInsets.all(16),
                  itemCount: controller.notifications.length,
                  separatorBuilder: (context, index) => verticalSpace10,
                  itemBuilder: (context, index) {
                    final notification = controller.notifications[index];
                    return NotificationCard(
                      notification: notification,
                      onTap: () => controller.markAsRead(notification.id ?? ''),
                      onDelete: () =>
                          controller.deleteNotification(notification.id ?? ''),
                    );
                  },
                ),
              ),
            ),

            // Pagination Widget
            if (controller.totalPage.value > 1)
              CommonPaginationWidget(
                totalPage: controller.totalPage.value,
                currentPage: controller.currentPage.value,
                totalItem: controller.totalItem.value,
                limit: controller.limit.value,
                onPageChanged: controller.onPageChanged,
              ),
          ],
        );
      }),
    );
  }
}

class NotificationCard extends StatelessWidget {
  final NotificationItem notification;
  final VoidCallback onTap;
  final VoidCallback? onDelete;

  const NotificationCard({
    super.key,
    required this.notification,
    required this.onTap,
    this.onDelete,
  });

  @override
  Widget build(BuildContext context) {
    final isRead = notification.isRead ?? false;

    return Dismissible(
      key: Key(notification.id ?? ''),
      direction: DismissDirection.endToStart,
      confirmDismiss: (direction) async {
        return await showDialog(
          context: context,
          builder: (BuildContext context) {
            return AlertDialog(
              title: const Text('Delete Notification'),
              content: const Text(
                  'Are you sure you want to delete this notification?'),
              actions: [
                TextButton(
                  onPressed: () => Navigator.of(context).pop(false),
                  child: const Text('Cancel'),
                ),
                TextButton(
                  onPressed: () => Navigator.of(context).pop(true),
                  child: const Text('Delete',
                      style: TextStyle(color: AppColors.red)),
                ),
              ],
            );
          },
        );
      },
      onDismissed: (direction) {
        if (onDelete != null) onDelete!();
      },
      background: Container(
        alignment: Alignment.centerRight,
        padding: const EdgeInsets.only(right: 20),
        decoration: BoxDecoration(
          color: AppColors.red,
          borderRadius: BorderRadius.circular(12),
        ),
        child: const Icon(
          Icons.delete,
          color: AppColors.white,
          size: 30,
        ),
      ),
      child: GestureDetector(
        onTap: onTap,
        child: Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: isRead ? AppColors.white : AppColors.green.withOpacity(0.05),
            borderRadius: BorderRadius.circular(12),
            border: Border.all(
              color: isRead
                  ? AppColors.grey.withOpacity(0.2)
                  : AppColors.green.withOpacity(0.3),
              width: 1,
            ),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(0.05),
                blurRadius: 4,
                offset: const Offset(0, 2),
              ),
            ],
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  CircleAvatar(
                    backgroundColor:
                        _getTypeColor(notification.type).withOpacity(0.15),
                    child: Icon(
                      _getTypeIcon(notification.type),
                      color: _getTypeColor(notification.type),
                    ),
                  ),
                  horizontalSpace10,
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Expanded(
                              child: Text(
                                notification.title ?? 'Notification',
                                style: f16BoldBlack.copyWith(
                                  color:
                                      isRead ? AppColors.grey : AppColors.black,
                                ),
                              ),
                            ),
                            if (!isRead)
                              Container(
                                padding: const EdgeInsets.symmetric(
                                    horizontal: 8, vertical: 4),
                                decoration: BoxDecoration(
                                  color: AppColors.green,
                                  borderRadius: BorderRadius.circular(12),
                                ),
                                child: const Text(
                                  "New",
                                  style: f12BoldWhite,
                                ),
                              ),
                          ],
                        ),
                        verticalSpace5,
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text(
                              _formatDate(notification.createdAt),
                              style: f12RegularGrey,
                            ),
                            if (onDelete != null)
                              GestureDetector(
                                onTap: () async {
                                  final confirm = await showDialog(
                                    context: context,
                                    builder: (BuildContext context) {
                                      return AlertDialog(
                                        title:
                                            const Text('Delete Notification'),
                                        content: const Text(
                                            'Are you sure you want to delete this notification?'),
                                        actions: [
                                          TextButton(
                                            onPressed: () =>
                                                Navigator.of(context)
                                                    .pop(false),
                                            child: const Text('Cancel'),
                                          ),
                                          TextButton(
                                            onPressed: () =>
                                                Navigator.of(context).pop(true),
                                            child: const Text('Delete',
                                                style: TextStyle(
                                                    color: AppColors.red)),
                                          ),
                                        ],
                                      );
                                    },
                                  );
                                  if (confirm == true) {
                                    onDelete!();
                                  }
                                },
                                child: Icon(
                                  Icons.delete_outline,
                                  color: AppColors.red.withOpacity(0.7),
                                  size: 20,
                                ),
                              ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              if (notification.body != null) ...[
                verticalSpace10,
                Text(
                  notification.body!,
                  style: f14RegularBlack.copyWith(
                    color: isRead ? AppColors.grey : AppColors.black,
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }

  String _formatDate(DateTime? date) {
    if (date == null) return '';

    final now = DateTime.now();
    final difference = now.difference(date);

    if (difference.inDays == 0) {
      final timeFormat = DateFormat('hh:mm a').format(date);
      if (difference.inHours == 0) {
        if (difference.inMinutes == 0) {
          return 'Just now';
        }
        return '${difference.inMinutes}m ago  |  $timeFormat';
      }
      return '${difference.inHours}h ago  |  $timeFormat';
    } else if (difference.inDays == 1) {
      return 'Yesterday  |  ${DateFormat('hh:mm a').format(date)}';
    } else if (difference.inDays < 7) {
      return '${difference.inDays}d ago  |  ${DateFormat('hh:mm a').format(date)}';
    } else {
      return '${DateFormat('MMM dd, yyyy').format(date)}  |  ${DateFormat('hh:mm a').format(date)}';
    }
  }

  IconData _getTypeIcon(String? type) {
    if (type == null) return Icons.notifications;

    switch (type.toLowerCase()) {
      case 'order':
        return Icons.shopping_bag;
      case 'payment':
        return Icons.credit_card;
      case 'alert':
        return Icons.warning;
      case 'success':
        return Icons.check_circle;
      case 'cancelled':
        return Icons.cancel;
      default:
        return Icons.notifications;
    }
  }

  Color _getTypeColor(String? type) {
    if (type == null) return AppColors.green;

    switch (type.toLowerCase()) {
      case 'order':
        return AppColors.green;
      case 'payment':
        return AppColors.blue;
      case 'alert':
        return AppColors.red;
      case 'success':
        return AppColors.green;
      case 'cancelled':
        return AppColors.red;
      default:
        return AppColors.green;
    }
  }
}
