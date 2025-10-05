import 'package:vfoods/core/helpers/exports.dart';
import 'package:vfoods/services/socket/user_socket_service.dart';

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
      // prmData = '747157090561874529127953';
    }
    initializeController();

    super.onInit();
  }

  initializeController() {
    if (prmData == null) {
      Get.put(AdminSocketService(), permanent: true);
    } else {
      Get.put(UserSocketService(), permanent: true);
    }
  }

  void fetchInventory() async {
    try {
      loading(true);
      final response = await apiService.getInventory();
      inventoryData(response);
    } catch (e) {
      ErrorHandler.handleError(e);
    } finally {
      loading(false);
    }
  }
}
