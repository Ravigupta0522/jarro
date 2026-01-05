import 'package:vfoods/core/helpers/exports.dart';
import 'package:vfoods/features/jarro_user/notifications/view/widgets/notification_card.dart';
import 'package:vfoods/features/notifications/controllers/notification_controller.dart';

class UserNotificationScreen extends GetView<NotificationController> {
  const UserNotificationScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.white,
      appBar: _buildAppBar(),
      body: _buildBody(),
    );
  }

  /// ================== APP BAR ==================
  PreferredSizeWidget _buildAppBar() {
    return AppBar(
      title: const Text("Notifications"),
      backgroundColor: AppColors.green,
      foregroundColor: AppColors.white,
      elevation: 1,
      actions: [
        IconButton(
          icon: const Icon(Icons.refresh),
          onPressed: controller.refreshAll,
        ),
      ],
    );
  }

  /// ================== BODY ==================
  Widget _buildBody() {
    return Column(
      children: [
        _buildNotificationList(),
        _buildPagination(),
      ],
    );
  }

  /// ================== LIST + LOADING ==================
  Widget _buildNotificationList() {
    return Expanded(
      child: Obx(() {
        if (controller.isLoadingHistory.value) {
          return const Center(child: CircularProgressIndicator());
        }

        if (controller.notifications.isEmpty) {
          return _buildEmptyState();
        }

        return RefreshIndicator(
          onRefresh: controller.refreshAll,
          child: ListView.separated(
            padding: const EdgeInsets.all(16),
            itemCount: controller.notifications.length,
            separatorBuilder: (_, __) => verticalSpace10,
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
        );
      }),
    );
  }

  /// ================== EMPTY STATE ==================
  Widget _buildEmptyState() {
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

  /// ================== PAGINATION ==================
  Widget _buildPagination() {
    return Obx(() {
      if (controller.totalPage.value <= 1) {
        return const SizedBox.shrink();
      }

      return CommonPaginationWidget(
        totalPage: controller.totalPage.value,
        currentPage: controller.currentPage.value,
        totalItem: controller.totalItem.value,
        limit: controller.limit.value,
        onPageChanged: controller.onPageChanged,
      );
    });
  }
}
