import 'package:vfoods/core/helpers/exports.dart';
import 'package:vfoods/core/models/response_model/inventory/inventory_response.dart';

class InventoryController extends GetxController {
  final apiService = DioClient().apiService;
  Rx<GetInventoryResponse?> inventoryData = Rx<GetInventoryResponse?>(null);
  RxBool loading = true.obs;

  @override
  void onInit() {
    super.onInit();
    fetchInventory();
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
