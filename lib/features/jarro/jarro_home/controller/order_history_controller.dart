import 'package:vfoods/core/helpers/exports.dart';
import 'package:vfoods/core/models/response_model/user_order/order_history_response.dart';

class OrderHistoryController extends GetxController {
  final apiService = DioClient().apiService;
  RxList<OrderHistory> orderHistory = RxList<OrderHistory>();
  String? userMobile;

  @override
  void onReady() {
    // userMobile = StorageService().userMobile;
    userMobile = '9876543210';
    getOrderHistory();
    super.onReady();
  }

  Future<void> getOrderHistory() async {
    // try {
    if (userMobile == null) return;
    var res =
        await apiService.getUserOrders(mobile: userMobile, status: 'pending');
    orderHistory.assignAll(res.orders ?? []);
    // } catch (e) {
    //   ErrorHandler.handleError(e);
    // }
  }
}
