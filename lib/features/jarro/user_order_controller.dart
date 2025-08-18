import 'dart:developer';

import 'package:vfoods/core/helpers/exports.dart';
import 'package:vfoods/core/models/response_model/menu/create_menu_response.dart';
import 'package:vfoods/core/models/response_model/user_order/user_order_response.dart';

class UserOrderController extends GetxController {
  final apiService = DioClient().apiService;
  final DashboardController dashboardController = Get.find();

  Rx<QrInfoResponse?> qrInfoResponse = Rx<QrInfoResponse?>(null);
  RxList<MenuItem> menuList = RxList.empty();
  RxInt capacity = 1.obs;
  RxBool loading = true.obs;

  @override
  void onReady() {
    super.onReady();
    getOrderResponse();
    getMenuList();
  }

  void getMenuList() async {
    try {
      loading(true);
      var res = await apiService.getMenuList();
      menuList(res.menuItems);
      log("✅ Menu list fetched successfully. Total items: ${menuList.length}");
      loading(false);
    } catch (e) {
      loading(false);
      ErrorHandler.handleError(e);
    }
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
