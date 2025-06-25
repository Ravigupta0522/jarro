import 'package:get/get_rx/src/rx_types/rx_types.dart';
import 'package:get/get_state_manager/src/simple/get_controllers.dart';
import 'package:vfoods/core/models/response_model/user_order/user_order_response.dart';
import 'package:vfoods/services/network/dio_client.dart';
import 'package:vfoods/services/network/error_handler.dart';

class UserOrderController extends GetxController {
  final apiService = DioClient().apiService;

  RxList<Table> tableList = RxList.empty();

  Rx<Table?> selectedOrder = Rx<Table?>(null);

  RxString message = ''.obs;

  Rx<Restaurant?> restaurant = Rx<Restaurant?>(null);

  RxBool loading = true.obs;

  @override
  void onReady() {
    super.onReady();
    getOrderResponse(); // Call the fetch method when the controller is ready
  }

  void getOrderResponse() async {
    try {
      loading(true); // Set loading to true

      var res = await apiService.getOrderResponse(); // Call the API service

      selectedOrder(res.table);

      message(res.message ?? ''); // Use empty string if message is null

      restaurant(res.table?.restaurant);

      if (res.table != null && !tableList.contains(res.table)) {
        tableList.add(res.table!);
      }
    } catch (e) {
      ErrorHandler.handleError(e); // Handle error using your ErrorHandler
    } finally {
      loading(false); // Set loading to false, regardless of success or failure
    }
  }

  void clearOrderData() {
    selectedOrder.value = null;
    tableList.clear();
    message.value = '';
    restaurant.value = null;
  }
}
