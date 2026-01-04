import 'dart:developer';
import 'package:vfoods/core/helpers/exports.dart';
import 'package:vfoods/core/models/response_model/notifications/NotificationHistory.dart';
import 'package:vfoods/core/models/response_model/notifications/CountNotification.dart';

class NotificationController extends GetxController {
  final apiService = DioClient().apiService;

  // Observables
  final RxInt unreadCount = 0.obs;
  final RxList<NotificationItem> notifications = <NotificationItem>[].obs;
  final RxBool isLoadingCount = false.obs;
  final RxBool isLoadingHistory = false.obs;

  // Pagination
  final RxInt totalItem = 0.obs;
  final RxInt totalPage = 0.obs;
  final RxInt currentPage = 1.obs;
  final RxInt limit = 20.obs;

  @override
  void onInit() {
    super.onInit();
    log('NotificationController initialized', name: 'NotificationController');
  }

  /// Fetch unread notification count from API
  Future<void> getUnreadNotificationCount() async {
    try {
      final String? mobileNumber = StorageService().userMobile;

      if (mobileNumber == null || mobileNumber.isEmpty) {
        log('Mobile number not available', name: 'NotificationCount');
        return;
      }

      isLoadingCount(true);

      final CountNotification res = await apiService.getUnreadNotificationCount(
        mobileNumber: mobileNumber,
      );

      unreadCount(res.data?.unreadCount ?? 0);
      log('Unread count: ${unreadCount.value}', name: 'NotificationCount');
    } catch (e) {
      log('Error fetching unread count: $e', name: 'NotificationCount');
      ErrorHandler.handleError(e);
    } finally {
      isLoadingCount(false);
    }
  }

  /// Fetch notification history from API
  Future<void> getNotificationHistory() async {
    try {
      final String? mobileNumber = StorageService().userMobile;

      if (mobileNumber == null || mobileNumber.isEmpty) {
        log('Mobile number not available', name: 'NotificationHistory');
        return;
      }

      isLoadingHistory(true);

      final NotificationHistory res = await apiService.getNotificationHistory(
        mobileNumber: mobileNumber,
        page: currentPage.value,
        limit: limit.value,
      );

      notifications(res.data ?? []);

      if (res.pagination != null) {
        totalItem(res.pagination!.totalNotifications ?? 0);
        totalPage(res.pagination!.totalPages ?? 0);
        currentPage(res.pagination!.page ?? 1);
        limit(res.pagination!.limit ?? 20);
      }

      log('Notifications fetched: ${notifications.length}',
          name: 'NotificationHistory');
    } catch (e) {
      log('Error fetching notifications: $e', name: 'NotificationHistory');
      ErrorHandler.handleError(e);
    } finally {
      isLoadingHistory(false);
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

  /// Handle page change for pagination
  void onPageChanged(int page) {
    if (page == currentPage.value) return;
    currentPage(page);
    getNotificationHistory();
  }
}
