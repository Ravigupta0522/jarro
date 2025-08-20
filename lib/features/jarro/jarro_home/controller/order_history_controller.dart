import 'package:vfoods/core/helpers/exports.dart';
import 'package:vfoods/core/models/response_model/user_order/place_order_response.dart';

class OrderHistoryController extends GetxController {
  final apiService = DioClient().apiService;
  RxList<OrderResponse> orderHistory = RxList<OrderResponse>();

  @override
  void onReady() {
    super.onReady();
  }

  Future<void> getOrderHistory() async {
    try {
      // var res = await apiService.getOrderHistory(dashboardController.prmData!);
      // orderHistory.assignAll(res);
    } catch (e) {
      ErrorHandler.handleError(e);
    }
  }
}
