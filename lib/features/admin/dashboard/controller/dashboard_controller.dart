import 'package:vfoods/core/helpers/exports.dart';
import 'package:vfoods/features/admin/orders/controller/admin_order_controller.dart';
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
      // prmData = '322023439939408761575399';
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
    try {
      loading(true);
      final response = await apiService.getInventory();
      inventoryData(response);
    } catch (e, stackTrace) {
      ErrorHandler.handleError(e, stackTrace: stackTrace);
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
