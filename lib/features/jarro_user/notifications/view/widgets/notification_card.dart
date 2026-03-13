import 'package:vfoods/core/models/response_model/notifications/notification_history.dart';

import '../../../../../core/helpers/exports.dart';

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
      key: Key(notification.id ?? UniqueKey().toString()),
      direction: DismissDirection.endToStart,
      confirmDismiss: (_) async {
        return await _confirmDelete(context);
      },
      onDismissed: (_) {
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
                          children: [
                            Expanded(
                              child: Text(
                                notification.title ??
                                    AppStrings.notification.tr,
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
                                child: Text(
                                  AppStrings.newLabel.tr,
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
                              Helpers.format(notification.createdAt),
                              style: f12RegularGrey,
                            ),
                            if (onDelete != null)
                              GestureDetector(
                                onTap: () async {
                                  final confirm = await _confirmDelete(context);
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

  /// ---------------- Helpers ----------------

  Future<bool?> _confirmDelete(BuildContext context) {
    return showDialog<bool>(
      context: context,
      builder: (_) => AlertDialog(
        title: Text(AppStrings.deleteNotification.tr),
        content: Text(AppStrings.deleteNotificationConfirmation.tr),
        actions: [
          TextButton(
            onPressed: () => Get.back(result: false),
            child: Text(AppStrings.cancel.tr),
          ),
          TextButton(
            onPressed: () => Get.back(result: true),
            child: Text(
              AppStrings.delete.tr,
              style: const TextStyle(color: AppColors.red),
            ),
          ),
        ],
      ),
    );
  }

  IconData _getTypeIcon(String? type) {
    switch (type?.toLowerCase()) {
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
    switch (type?.toLowerCase()) {
      case 'payment':
        return AppColors.blue;
      case 'alert':
      case 'cancelled':
        return AppColors.red;
      case 'success':
      case 'order':
      default:
        return AppColors.green;
    }
  }
}
