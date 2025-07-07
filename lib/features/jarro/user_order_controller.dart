import 'package:vfoods/core/helpers/exports.dart';
import 'package:vfoods/core/models/response_model/user_order/user_order_response.dart';

class UserOrderController extends GetxController {
  final apiService = DioClient().apiService;
  final DashboardController dashboardController = Get.find();

  Rx<QrInfoResponse?> qrInfoResponse = Rx<QrInfoResponse?>(null);
  RxInt capacity = 1.obs;
  RxBool loading = true.obs;

  @override
  void onReady() {
    super.onReady();
    getOrderResponse();
  }

  void getOrderResponse() async {
    try {
      loading(true);
      var res = await apiService.getTableInfo(dashboardController.prmData!);
      loading(false);
      qrInfoResponse(res);
    } catch (e) {
      loading(false);
      ErrorHandler.handleError(e);
    }
  }
}
