import 'dart:developer';

import 'package:vfoods/core/helpers/exports.dart';
import 'package:vfoods/core/models/request_model/users/user_menu_request.dart';
import 'package:vfoods/core/models/response_model/menu/common_menu_res.dart';
import 'package:vfoods/core/models/response_model/user_order/user_order_response.dart';

class UserOrderController extends GetxController {
  final apiService = DioClient().apiService;
  final DashboardController dashboardController = Get.find();
  Rx<QrInfoResponse?> qrInfoResponse = Rx<QrInfoResponse?>(null);
  RxList<MenuItem> menuList = RxList.empty();
  RxList<MenuItem> menuCartList = RxList.empty();
  Rxn<MenuItem> menuDetails = Rxn<MenuItem>();
  RxBool loading = true.obs;

  @override
  void onReady() {
    super.onReady();
    getOrderResponse();
    getMenuList();
    getMenuDetails();
  }

  void onQuantityChanged(int quantity, int index) {
    if (quantity <= 0) {
      menuCartList.remove(menuList[index]);
    } else {
      menuList[index].quantity = quantity;
    }
    menuList.refresh();
  }

  void getMenuList() async {
    try {
      loading(true);
      var res = await apiService.userGetMenu(
        UserMenuRequest(
          restaurantId: '67ccd3ce0ecd779af0229be9',
          isCategoryListRequired: false, // categories nahi chahiye
        ),
      );

      menuList.assignAll(res.menuItems ?? []);
      log("✅ Menu list fetched: ${menuList.length} items");
    } catch (e) {
      log("❌ Error fetching menu list: $e");
    } finally {
      loading(false);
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

  void getMenuDetails() async {
    try {
      loading(true);
      var res = await apiService.getMenuDetails('68a2b9d35f93265e6817ecf5');
      menuDetails(res);
      loading(false);
    } catch (e, stack) {
      loading(false);
      log("❌ Error fetching menu details: $e", stackTrace: stack);
      ErrorHandler.handleError(e);
    }
  }
}
