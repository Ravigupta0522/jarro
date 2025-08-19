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
  Rxn<MenuItem> menuDetails = Rxn<MenuItem>();
  RxBool loading = true.obs;
  RxMap<String, int> itemQuantities = <String, int>{}.obs;

  void incrementQuantity(String itemKey) {
    if (itemQuantities.containsKey(itemKey)) {
      itemQuantities[itemKey] = itemQuantities[itemKey]! + 1;
    } else {
      itemQuantities[itemKey] = 1;
    }
  }

  void decrementQuantity(String itemKey) {
    if (itemQuantities.containsKey(itemKey) && itemQuantities[itemKey]! > 0) {
      itemQuantities[itemKey] = itemQuantities[itemKey]! - 1;
    }
  }

  int getQuantity(String itemKey) {
    return itemQuantities[itemKey] ?? 0;
  }

  @override
  void onReady() {
    super.onReady();
    getOrderResponse();
    getMenuList();
    getMenuDetails();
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
