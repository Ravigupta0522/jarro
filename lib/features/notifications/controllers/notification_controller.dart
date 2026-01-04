import 'dart:developer';
import 'package:vfoods/core/helpers/exports.dart';
import 'package:vfoods/core/common/models/NotificationHistory.dart';

class NotificationController extends GetxController {
  final apiService = DioClient().apiService;
  final AuthController authController = Get.find<AuthController>();

  // Observables
  RxInt unreadCount = 0.obs;
  RxList<NotificationItem> notifications = <NotificationItem>[].obs;
  RxBool isLoadingCount = false.obs;
  RxBool isLoadingHistory = false.obs;

  // Pagination
  RxInt totalItem = 0.obs,
      totalPage = 0.obs,
      currentPage = 1.obs,
      limit = 20.obs;

  @override
  void onInit() {
    super.onInit();
    getNotificationHistory();
  }

  /// Fetch unread notification count from API
  Future<void> getUnreadNotificationCount() async {
    try {
      String? mobileNumber = authController.user.value?.mobile;

      if (mobileNumber == null || mobileNumber.isEmpty) {
        log('Mobile number not available', name: 'NotificationCount');
        return;
      }

      isLoadingCount(true);

      var res = await apiService.getUnreadNotificationCount(
        mobileNumber: mobileNumber,
      );

      unreadCount(res.data?.unreadCount ?? 0);
      isLoadingCount(false);

      log("Unread count fetched: ${unreadCount.value}",
          name: 'NotificationCount');
    } catch (e) {
      isLoadingCount(false);
      ErrorHandler.handleError(e);
    }
  }

  /// Fetch notification history from API
  Future<void> getNotificationHistory() async {
    try {
      String? mobileNumber = authController.user.value?.mobile;

      if (mobileNumber == null || mobileNumber.isEmpty) {
        log('Mobile number not available', name: 'NotificationHistory');
        return;
      }

      isLoadingHistory(true);

      var res = await apiService.getNotificationHistory(
        mobileNumber: mobileNumber,
        page: currentPage(),
        limit: limit(),
      );

      notifications(res.data?.notifications ?? []);

      // Update pagination info from response
      if (res.data?.pagination != null) {
        totalItem(res.data!.pagination.totalCount);
        totalPage(res.data!.pagination.totalPages);
        currentPage(res.data!.pagination.page);
        limit(res.data!.pagination.limit);
      }

      isLoadingHistory(false);

      log("Notifications fetched: ${notifications.length}",
          name: 'NotificationHistory');
    } catch (e) {
      isLoadingHistory(false);
      ErrorHandler.handleError(e);
    }
  }

  /// Mark notification as read in local list
  void markAsRead(String notificationId) {
    final index = notifications.indexWhere((n) => n.id == notificationId);
    if (index != -1) {
      notifications[index].isRead = true;
      notifications.refresh();
    }
  }

  /// Refresh both count and history
  Future<void> refreshAll() async {
    await Future.wait([
      getUnreadNotificationCount(),
      getNotificationHistory(),
    ]);
  }
}
