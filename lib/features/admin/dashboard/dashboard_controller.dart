import 'package:vfoods/core/helpers/exports.dart';
import 'package:vfoods/features/admin/orders/admin_order_controller.dart';
import 'package:vfoods/features/notifications/controllers/notification_controller.dart';

import '../../../core/models/response_model/inventory/inventory_response.dart';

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
    initializeController();

    // Listen to screen changes and clear order filters when leaving orders screen
    ever(selectedScreen, (screen) {
      if (screen != HomeScreenType.order) {
        try {
          final orderController = Get.find<AdminOrderController>();
          orderController.clearAllFilters();
        } catch (_) {
          // Controller not initialized yet, ignore
        }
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
    // Initialize notification controller for both admin and user
    Get.put(NotificationController(), permanent: true);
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
}
