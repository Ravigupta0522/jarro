import 'package:vfoods/core/helpers/exports.dart';
import 'package:vfoods/features/admin/orders/controller/admin_order_controller.dart';
import 'package:vfoods/services/local_db_service.dart';
import '../../analytics/controller/analytics_controller.dart';

import '../../../../core/models/response_model/inventory/inventory_response.dart';

class DashboardController extends GetxController {
  Rx<HomeScreenType> selectedScreen =
      Rx<HomeScreenType>(HomeScreenType.dashboard);
  final AuthController authController = Get.find<AuthController>();
  final apiService = DioClient().apiService;
  Rx<GetInventoryResponse?> inventoryData = Rx<GetInventoryResponse?>(null);
  RxBool loading = true.obs;
  String? prmData;

  @override
  void onInit() {
    if (!kDebugMode) {
      prmData = Uri.base.queryParameters['data'];
    } else {
      // comment this line to open admin panel
      //prmData = '322023439939408761575399';
    }

    if (StorageService().accessToken != null) {
      initializeController();
    }

    ever(selectedScreen, (screen) {
      if (screen != HomeScreenType.order) {
        try {
          final orderController = Get.find<AdminOrderController>();
          orderController.clearAllFilters();
        } catch (_) {}
      }
    });

    super.onInit();
  }

  initializeController() {
    if (prmData == null) {
      Get.put(AdminSocketService(), permanent: true);
    } else {
      Get.put(UserSocketService(), permanent: true);
    }

    if (prmData == null) {
      fetchInventory();
      Get.put(AnalyticsController()); // Initialize Analytics
    }
  }

  void fetchInventory() async {
    final syncController = Get.find<SyncController>();
    try {
      loading(true);
      
      // 1. Try loading from local database first
      final localData = await LocalDatabaseService.instance.getInventory();
      if (localData != null) {
        inventoryData(GetInventoryResponse.fromJson(localData));
        syncController.setStatus(SyncStatus.partiallySynced);
      }

      // 2. Fetch from API
      if (syncController.isOnline) {
        syncController.setStatus(SyncStatus.syncing);
        final response = await apiService.getInventory();
        inventoryData(response);
        
        // 3. Save to local database
        await LocalDatabaseService.instance.saveInventory(response.toJson());
        syncController.setStatus(SyncStatus.synced);
      }
    } catch (e, stackTrace) {
      if (inventoryData.value == null) {
        ErrorHandler.handleError(e, stackTrace: stackTrace);
      }
      syncController.setStatus(SyncStatus.offline);
    } finally {
      loading(false);
    }
  }

  // Language state
  final RxString languageCode = 'en'.obs;

  void updateLanguage(String code) {
    languageCode.value = code;
    StorageService().setLanguageCode(code);
    Get.updateLocale(Locale(code, code == 'hi' ? 'IN' : 'US'));
  }

  @override
  void onReady() {
    super.onReady();
    // Initialize language from storage
    final savedLang = StorageService().languageCode;
    languageCode.value = savedLang;
  }
}
