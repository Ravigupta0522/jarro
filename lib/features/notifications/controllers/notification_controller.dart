import 'dart:developer';
import 'package:vfoods/core/helpers/exports.dart';
import 'package:vfoods/core/models/response_model/notifications/NotificationHistory.dart';
import 'package:vfoods/core/models/response_model/notifications/CountNotification.dart';

class NotificationController extends GetxController {
  final apiService = DioClient().apiService;

  final RxInt unreadCount = 0.obs;
  final RxList<NotificationItem> notifications = <NotificationItem>[].obs;
  final RxBool isLoadingCount = false.obs;
  final RxBool isLoadingHistory = false.obs;

  final RxInt totalItem = 0.obs;
  final RxInt totalPage = 0.obs;
  final RxInt currentPage = 1.obs;
  final RxInt limit = 20.obs;

  @override
  void onInit() {
    super.onInit();
    log('NotificationController initialized', name: 'NotificationController');
  }

  String? get _mobileNumber => StorageService().userMobile;

  Future<void> getUnreadNotificationCount() async {
    try {
      if (_mobileNumber == null || _mobileNumber!.isEmpty) {
        log('Mobile number not available', name: 'NotificationCount');
        return;
      }

      isLoadingCount(true);

      final CountNotification res = await apiService.getUnreadNotificationCount(
        mobileNumber: _mobileNumber!,
      );

      unreadCount(res.data?.unreadCount ?? 0);
      log('Unread count: ${unreadCount.value}', name: 'NotificationCount');
    } catch (e) {
      log('Error: $e', name: 'NotificationCount');
      ErrorHandler.handleError(e);
    } finally {
      isLoadingCount(false);
    }
  }

  Future<void> getNotificationHistory() async {
    try {
      if (_mobileNumber == null || _mobileNumber!.isEmpty) {
        log('Mobile number not available', name: 'NotificationHistory');
        return;
      }

      isLoadingHistory(true);

      final NotificationHistory res = await apiService.getNotificationHistory(
        mobileNumber: _mobileNumber!,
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

      log('Fetched: ${notifications.length}', name: 'NotificationHistory');
    } catch (e) {
      log('Error: $e', name: 'NotificationHistory');
      ErrorHandler.handleError(e);
    } finally {
      isLoadingHistory(false);
    }
  }

  void markAsRead(String notificationId) {
    final index = notifications.indexWhere((n) => n.id == notificationId);
    if (index != -1) {
      notifications[index].isRead = true;
      notifications.refresh();
    }
  }

  Future<void> deleteNotification(String notificationId) async {
    try {
      if (_mobileNumber == null || _mobileNumber!.isEmpty) {
        log('Mobile number not available', name: 'DeleteNotification');
        return;
      }

      final response = await apiService.deleteNotification(
        notificationId,
        _mobileNumber!,
      );

      if (response.success == true) {
        notifications.removeWhere((n) => n.id == notificationId);
        await getUnreadNotificationCount();

        log('Deleted successfully', name: 'DeleteNotification');
        _showSuccessMessage('Notification deleted successfully');
      }
    } catch (e) {
      log('Error: $e', name: 'DeleteNotification');
      ErrorHandler.handleError(e);
    }
  }

  Future<void> refreshAll() async {
    await Future.wait([
      getUnreadNotificationCount(),
      getNotificationHistory(),
    ]);
  }

  void onPageChanged(int page) {
    if (page == currentPage.value) return;
    currentPage(page);
    getNotificationHistory();
  }

  void _showSuccessMessage(String message) {
    Get.snackbar(
      'Success',
      message,
      snackPosition: SnackPosition.BOTTOM,
      backgroundColor: AppColors.green,
      colorText: AppColors.white,
      duration: const Duration(seconds: 2),
    );
  }
}
