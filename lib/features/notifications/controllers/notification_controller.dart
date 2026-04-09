import 'dart:developer';
import 'package:vfoods/core/helpers/exports.dart';
import 'package:vfoods/services/local_db_service.dart';
import 'package:vfoods/core/models/response_model/notifications/notification_history.dart';
import 'package:vfoods/core/models/response_model/notifications/count_notification.dart';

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

  String? get _mobileNumber => StorageService().userMobile;

  @override
  void onReady() {
    super.onReady();

    // Only refresh if we have a mobile number (user side only)
    if (_mobileNumber != null && _mobileNumber!.isNotEmpty) {
      refreshAll();
    }
  }

  Future<void> getUnreadNotificationCount() async {
    final syncController = Get.find<SyncController>();
    try {
      if (_mobileNumber == null || _mobileNumber!.isEmpty) {
        return;
      }

      // Check if we are in admin mode (prmData is null)
      if (Get.isRegistered<DashboardController>() &&
          Get.find<DashboardController>().prmData == null) {
        return;
      }

      isLoadingCount(true);

      // 1. Try loading from local database first
      final localData = await LocalDatabaseService.instance.getNotificationCount(_mobileNumber!);
      if (localData != null) {
        final res = CountNotificationResponce.fromJson(localData);
        unreadCount(res.data?.unreadCount ?? 0);
        syncController.setStatus(SyncStatus.partiallySynced);
      }

      // 2. Fetch from API
      if (syncController.isOnline) {
        syncController.setStatus(SyncStatus.syncing);
        final CountNotificationResponce res =
            await apiService.getUnreadNotificationCount(
          mobileNumber: _mobileNumber!,
        );

        unreadCount(res.data?.unreadCount ?? 0);
        
        // 3. Save to local database
        await LocalDatabaseService.instance.saveNotificationCount(res.toJson(), _mobileNumber!);
        syncController.setStatus(SyncStatus.synced);
      }
    } catch (e) {
      syncController.setStatus(SyncStatus.offline);
      ErrorHandler.handleError(e);
    } finally {
      isLoadingCount(false);
    }
  }

  Future<void> getNotificationHistory() async {
    final syncController = Get.find<SyncController>();
    try {
      if (_mobileNumber == null || _mobileNumber!.isEmpty) {
        return;
      }

      isLoadingHistory(true);

      // 1. Try loading from local database first
      if (currentPage.value == 1) {
        final localData = await LocalDatabaseService.instance.getNotifications(_mobileNumber!);
        if (localData != null) {
          final res = NotificationHistoryResponce.fromJson(localData);
          _handleNotificationResponse(res);
          syncController.setStatus(SyncStatus.partiallySynced);
          isLoadingHistory(false);
        }
      }

      // 2. Fetch from API
      if (syncController.isOnline) {
        syncController.setStatus(SyncStatus.syncing);
        final NotificationHistoryResponce res =
            await apiService.getNotificationHistory(
          mobileNumber: _mobileNumber!,
          page: currentPage.value,
          limit: limit.value,
        );

        _handleNotificationResponse(res);

        // 3. Save to local database
        if (currentPage.value == 1) {
          await LocalDatabaseService.instance.saveNotifications(res.toJson(), _mobileNumber!);
        }
        syncController.setStatus(SyncStatus.synced);
      }
    } catch (e) {
      log('Error: $e', name: 'NotificationHistory');
      syncController.setStatus(SyncStatus.offline);
      ErrorHandler.handleError(e);
    } finally {
      isLoadingHistory(false);
    }
  }

  void _handleNotificationResponse(NotificationHistoryResponce res) {
    notifications(res.data ?? []);
    if (res.pagination != null) {
      totalItem(res.pagination!.totalNotifications ?? 0);
      totalPage(res.pagination!.totalPages ?? 0);
      currentPage(res.pagination!.page ?? 1);
      limit(res.pagination!.limit ?? 20);
    }
  }

  Future<void> markAsRead(String notificationId) async {
    try {
      if (_mobileNumber == null || _mobileNumber!.isEmpty) {
        return;
      }

      final index = notifications.indexWhere((n) => n.id == notificationId);
      if (index != -1) {
        notifications[index].isRead = true;
        notifications.refresh();
      }

      await apiService.markNotificationAsRead(
        notificationId,
        {'mobileNumber': _mobileNumber!},
      );
      await getUnreadNotificationCount();
    } catch (e) {
      // Don't show error to user as local state is already updated
    }
  }

  Future<void> deleteNotification(String notificationId) async {
    try {
      if (_mobileNumber == null || _mobileNumber!.isEmpty) {
        return;
      }

      final response = await apiService.deleteNotification(
        notificationId,
        _mobileNumber!,
      );

      if (response.success == true) {
        notifications.removeWhere((n) => n.id == notificationId);
        await getUnreadNotificationCount();
        _showSuccessMessage('Notification deleted successfully');
      }
    } catch (e) {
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
