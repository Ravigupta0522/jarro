import 'dart:developer';
import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:vfoods/core/helpers/exports.dart';
import 'package:vfoods/services/local_db_service.dart';
import 'package:vfoods/core/models/response_model/menu/common_menu_res.dart';
import 'package:vfoods/core/models/response_model/menu/menu_response.dart';

enum SyncStatus { synced, partiallySynced, offline, syncing }

class SyncController extends GetxController {
  final _status = SyncStatus.synced.obs;
  SyncStatus get status => _status.value;

  final _isOnline = true.obs;
  bool get isOnline => _isOnline.value;

  final RxList<String> _syncQueue = <String>[].obs;

  @override
  void onInit() {
    super.onInit();
    _checkInitialConnectivity();
    Connectivity().onConnectivityChanged.listen(_updateConnectivity);
    _loadSyncQueue();
  }

  @override
  void onReady() {
    super.onReady();
    // Start background sync on app launch
    syncAllData();
  }

  Future<void> _loadSyncQueue() async {
    final queue = await LocalDatabaseService.instance.getSyncQueue();
    _syncQueue.assignAll(queue);
  }

  Future<void> _checkInitialConnectivity() async {
    final result = await Connectivity().checkConnectivity();
    _updateConnectivity(result);
  }

  void _updateConnectivity(dynamic result) {
    bool connected = false;
    if (result is List<ConnectivityResult>) {
      connected = result.any((r) => r != ConnectivityResult.none);
    } else if (result is ConnectivityResult) {
      connected = result != ConnectivityResult.none;
    }

    _isOnline.value = connected;
    if (!connected) {
      _status.value = SyncStatus.offline;
    } else {
      // If we back online, retry queued syncs
      if (_syncQueue.isNotEmpty) {
        syncAllData();
      }
    }
  }

  void setStatus(SyncStatus newStatus) {
    if (_status.value == SyncStatus.syncing && newStatus == SyncStatus.partiallySynced) {
      // Don't downgrade status if we are currently syncing
      return;
    }
    _status.value = newStatus;
  }

  /// Automatically syncs all necessary data in the background
  Future<void> syncAllData() async {
    // 1. Check if user is logged in
    final storage = Get.find<StorageService>();
    if (storage.accessToken == null) return;

    // 2. Check connectivity
    if (!_isOnline.value) {
      _status.value = SyncStatus.offline;
      return;
    }

    try {
      // 3. Set status to syncing
      _status.value = SyncStatus.syncing;

      final apiService = DioClient().apiService;
      final localDb = LocalDatabaseService.instance;

      // 4. Perform background fetches in parallel with localized resilience
      await Future.wait([
        _syncModuleResilient("inventory", () => _syncInventory(apiService, localDb)),
        _syncModuleResilient("analytics", () => _syncAnalytics(apiService, localDb)),
        _syncModuleResilient("tables", () => _syncTables(apiService, localDb)),
        _syncModuleResilient("categories", () => _syncCategories(apiService, localDb)),
        _syncModuleResilient("menu", () => _syncMenu(apiService, localDb)),
        _syncModuleResilient("subscription", () => _syncSubscriptionPlans(apiService, localDb)),
        _syncModuleResilient("banners", () => _syncBanners(apiService, localDb)),
        _syncModuleResilient("settings", () => _syncSettings(apiService, localDb)),
        _syncModuleResilient("user_specific", () => _syncUserSpecificData(apiService, localDb)),
        _syncModuleResilient("admin_orders", () => _syncAdminOrders(apiService, localDb)),
        _syncModuleResilient("feedback", () => _syncAdminFeedback(apiService, localDb)),
        _syncModuleResilient("payments", () => _syncAdminPayments(apiService, localDb)),
      ]);

      // 5. Final status update based on whether anything is still in queue
      if (_syncQueue.isEmpty) {
        _status.value = SyncStatus.synced;
      } else {
        _status.value = SyncStatus.partiallySynced;
      }
    } catch (e) {
      log("Error during background sync: $e");
      _status.value = SyncStatus.offline;
    }
  }

  /// Helper for resilient sync with exponential backoff and queuing
  Future<void> _syncModuleResilient(String moduleName, Future<void> Function() syncTask) async {
    const int maxRetries = 2;
    int retryCount = 0;

    while (retryCount <= maxRetries) {
      try {
        await syncTask();
        // Success: remove from local DB queue and memory queue
        await LocalDatabaseService.instance.removeFromSyncQueue(moduleName);
        _syncQueue.remove(moduleName);
        return;
      } catch (e) {
        retryCount++;
        if (retryCount > maxRetries) {
          log("❌ Module $moduleName failed after $maxRetries retries. Queuing for later.");
          // Failure: add to queue
          await LocalDatabaseService.instance.addToSyncQueue(moduleName);
          if (!_syncQueue.contains(moduleName)) {
            _syncQueue.add(moduleName);
          }
          break;
        }
        
        // Exponential backoff: 2s, 4s
        final backoff = Duration(seconds: retryCount * 2);
        log("🔄 Retrying $moduleName in ${backoff.inSeconds}s (Attempt $retryCount/2)...");
        await Future.delayed(backoff);
      }
    }
  }

  Future<void> _syncUserSpecificData(ApiService api, LocalDatabaseService db) async {
    final mobile = Get.find<StorageService>().userMobile;
    if (mobile == null || mobile.isEmpty) return;

    await Future.wait([
      api.getUserInvoices(mobile: mobile).then((res) => db.saveUserInvoices(res.toJson(), mobile)),
      api.getUnreadNotificationCount(mobileNumber: mobile).then((res) => db.saveNotificationCount(res.toJson(), mobile)),
      api.getNotificationHistory(mobileNumber: mobile).then((res) => db.saveNotifications(res.toJson(), mobile)),
    ]);
  }

  Future<void> _syncAdminOrders(ApiService api, LocalDatabaseService db) async {
    await Future.wait([
      api.getOrdersCount().then((res) => db.saveOrderCounts(res.toJson())),
      api.getAdminOrders(page: 1, limit: 10).then((res) => db.saveOrders(res.toJson())),
    ]);
  }

  Future<void> _syncAdminFeedback(ApiService api, LocalDatabaseService db) async {
    final res = await api.getUserFeedback(page: 1, limit: 20);
    await db.saveFeedback(res.toJson());
  }

  Future<void> _syncAdminPayments(ApiService api, LocalDatabaseService db) async {
    final res = await api.getPaymentSubmissions(page: 1, limit: 10, status: 'pending');
    await db.savePaymentSubmissions(res.toJson(), status: 'pending');
  }

  Future<void> _syncInventory(ApiService api, LocalDatabaseService db) async {
    final res = await api.getInventory();
    await db.saveInventory(res.toJson());
  }

  Future<void> _syncAnalytics(ApiService api, LocalDatabaseService db) async {
    await Future.wait([
      api.getAnalyticsDashboard().then((res) => db.saveAnalyticsDashboard(res.toJson())),
      api.getMenuPerformance().then((res) => db.saveMenuPerformance(res.toJson())),
      api.getRevenueAnalytics().then((res) => db.saveRevenueAnalytics(res.toJson())),
      api.getOrderAnalytics().then((res) => db.saveOrderAnalytics(res.toJson())),
      api.getPaymentStats().then((res) => db.savePaymentStats(res.toJson())),
      api.getHourlyTrends().then((res) => db.saveHourlyTrends(res.toJson())),
    ]);
  }

  Future<void> _syncTables(ApiService api, LocalDatabaseService db) async {
    final res = await api.getTableList();
    await db.saveTables(res.toJson());
  }

  Future<void> _syncCategories(ApiService api, LocalDatabaseService db) async {
    final res = await api.getCategoryList();
    await db.saveCategories(res.toJson());
  }

  Future<void> _syncMenu(ApiService api, LocalDatabaseService db) async {
    try {
      final List<MenuItem> allItems = [];
      const int chunkSize = 25;
      const int maxPages = 4;

      for (int page = 1; page <= maxPages; page++) {
        log("🔄 Syncing Menu Page $page...");
        final res = await api.getMenuList(page: page, limit: chunkSize);
        final List<MenuItem> items = res.menuItems ?? [];
        allItems.addAll(items);
        
        final partialRes = MenuResponse(
          menuItems: allItems,
          page: res.page,
          limit: res.limit,
          totalItems: res.totalItems,
          totalPages: res.totalPages,
          filters: res.filters,
        );
        await db.saveMenu(partialRes.toJson());

        if (items.length < chunkSize) break;
      }
    } catch (e) {
      log("Sync Menu Error: $e");
      rethrow;
    }
  }

  Future<void> _syncSubscriptionPlans(ApiService api, LocalDatabaseService db) async {
    final res = await api.getSubscriptionPlans();
    await db.saveSubscriptionPlans(res.toJson());
  }

  Future<void> _syncBanners(ApiService api, LocalDatabaseService db) async {
    final res = await api.getBanners();
    await db.saveBanners(res.toJson());
  }

  Future<void> _syncSettings(ApiService api, LocalDatabaseService db) async {
    final res = await api.getPaymentGST();
    await db.savePaymentSettings(res.toJson());
  }
}
