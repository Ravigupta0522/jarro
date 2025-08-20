import 'dart:developer';
import 'package:vfoods/core/helpers/exports.dart';
import 'package:vfoods/core/models/request_model/users/place_order_request.dart';
import 'package:vfoods/core/models/request_model/users/user_menu_request.dart';
import 'package:vfoods/core/models/response_model/menu/common_menu_res.dart';
import 'package:vfoods/core/models/response_model/user_order/order_history_response.dart';
import 'package:vfoods/core/models/response_model/user_order/user_menu_response.dart';
import 'package:vfoods/core/models/response_model/user_order/qr_info_response.dart';
import 'package:vfoods/features/jarro/jarro_home/controller/order_history_controller.dart';

class UserOrderController extends GetxController {
  final apiService = DioClient().apiService;
  final DashboardController dashboardController = Get.find();
  Rx<QrInfoResponse?> qrInfoResponse = Rx<QrInfoResponse?>(null);
  RxList<MenuItem> menuList = RxList.empty();
  RxList<MenuItem> menuCartList = RxList.empty();
  RxList<FoodCategory> foodCategoryList = RxList.empty();
  Rxn<MenuItem> menuDetails = Rxn<MenuItem>();
  RxBool loading = true.obs;
  TextEditingController userNameController = TextEditingController();
  TextEditingController userMobileController = TextEditingController();
  final orderHistoryController =
      Get.put(OrderHistoryController(), permanent: true);
  @override
  void onReady() {
    super.onReady();
    getQrResponse();

    userMobileController.text = StorageService().userFullName ?? "";
    userNameController.text = StorageService().userMobile ?? "";
  }

  void onQuantityChanged(int quantity, int index) {
    if (quantity <= 0) {
      menuCartList.remove(menuList[index]);
    } else {
      menuList[index].quantity = quantity;
    }
    menuList.refresh();
  }

  Future<void> getMenuList() async {
    try {
      loading(true);
      var res = await apiService.userGetMenu(
        UserMenuRequest(
          restaurantId: qrInfoResponse.value!.table!.restaurant!.id!,
          isCategoryListRequired: true, // categories nahi chahiye
        ),
      );

      menuList.assignAll(res.menuItems ?? []);
      foodCategoryList.value = res.categories ?? [];
      log("✅ Menu list fetched: ${menuList.length} items");
    } catch (e) {
      log("❌ Error fetching menu list: $e");
    } finally {
      loading(false);
    }
  }

  void getQrResponse() async {
    try {
      loading(true);
      var res = await apiService.getTableInfo(dashboardController.prmData!);
      loading(false);
      qrInfoResponse(res);
      await getMenuList();
      await orderHistoryController.getOrderHistory();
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

  void placeOrder() async {
    try {
      var request = PlaceOrderRequest(
        user: UserInfo(
          // name: userNameController.text.trim(),
          // mobile: userMobileController.text.trim(),
          name: "Vineet",
          mobile: "9876543210",
        ),
        restaurantId: qrInfoResponse.value?.table?.restaurant?.id,
        tableId: qrInfoResponse.value?.table?.id,
        items: menuCartList
            .map((item) => OrderItem(
                  menuItemId: item.id,
                  quantity: item.quantity,
                ))
            .toList(),
        specialInstructions: null,
      );
      var res = await apiService.placeOrder(request);
      if (res != null) {
        log("✅ Order placed successfully: ");
      }
      orderHistoryController.orderHistory
          .add(OrderHistory.fromJson(res.order!.toJson()));
    } catch (e, stack) {
      log("❌ Error placing order: $e", stackTrace: stack);
      ErrorHandler.handleError(e);
    }
  }
}
