import 'dart:developer';
import 'package:vfoods/core/helpers/exports.dart';
import 'package:vfoods/core/models/request_model/users/place_order_request.dart';
import 'package:vfoods/core/models/request_model/users/user_menu_request.dart';
import 'package:vfoods/core/models/response_model/menu/common_menu_res.dart';
import 'package:vfoods/core/models/response_model/menu/menu_cart_item.dart';
import 'package:vfoods/core/models/response_model/user_order/user_menu_response.dart';
import 'package:vfoods/core/models/response_model/user_order/qr_info_response.dart';
import 'package:vfoods/features/jarro_user/jarro_home/controller/order_history_controller.dart';
import 'package:vfoods/features/jarro_user/jarro_home/widgets/order_placed_fullscreen.dart';
import 'package:vfoods/features/jarro_user/jarro_home/widgets/select_variant_bottom_sheet.dart';

class UserOrderController extends GetxController {
  final apiService = DioClient().apiService;
  final orderHistoryController =
      Get.put(OrderHistoryController(), permanent: true);
  final DashboardController dashboardController = Get.find();
  Rx<QrInfoResponse?> qrInfoResponse = Rx<QrInfoResponse?>(null);
  Rx<PaymentSettings?> paymentSettings = Rx<PaymentSettings?>(null);
  RxList<MenuItem> menuList = RxList.empty();
  RxList<MenuItem> filteredMenuList = RxList.empty();
  RxList<CartMenuItem> menuCartList = RxList.empty();
  RxList<FoodCategory> foodCategoryList = RxList.empty();
  RxMap<String, MenuVariants> selectedVariant = <String, MenuVariants>{}.obs;
  Rxn<MenuItem> menuDetails = Rxn<MenuItem>();
  TextEditingController userNameController = TextEditingController();
  TextEditingController userMobileController = TextEditingController();
  TextEditingController searchController = TextEditingController();
  TextEditingController instructionCntr = TextEditingController();
  RxSet<String> itemAddedOnce = <String>{}.obs;
  bool isCategoryListRequired = false;
  RxString selectedCategoryId = ''.obs;
  RxString searchQuery = ''.obs;
  RxBool updateUI = false.obs;
  RxBool loading = true.obs;
  RxnString parentOrderId = RxnString();

  @override
  void onReady() {
    super.onReady();
    // Save test mobile number for notifications
    StorageService().setUserInfo(['Test User', '8874327867']);
    getQrResponse();
  }

  Future<void> getMenuList({String? categoryId}) async {
    try {
      loading(true);
      var res = await apiService.userGetMenu(
        UserMenuRequest(
          restaurantId: qrInfoResponse.value!.table!.restaurant!.id!,
          categoryId: categoryId,
          isCategoryListRequired: isCategoryListRequired && categoryId == null,
          query: searchQuery.value.isEmpty ? null : searchQuery.value,
        ),
      );

      menuList.assignAll(res.menuItems ?? []);
      filteredMenuList.assignAll(res.menuItems ?? []);
      if (categoryId == null) {
        foodCategoryList.assignAll(res.categories ?? []);
      }
    } catch (e) {
      log("❌ Error fetching menu list: $e");
      menuList.clear();
    } finally {
      loading(false);
    }
  }

  Future<void> filteredMenu({String? categoryId}) async {
    try {
      loading(true);
      var res = await apiService.userGetMenu(
        UserMenuRequest(
          restaurantId: qrInfoResponse.value!.table!.restaurant!.id!,
          categoryId: categoryId,
          isCategoryListRequired: isCategoryListRequired && categoryId == null,
          query: searchQuery.value.isEmpty ? null : searchQuery.value,
        ),
      );

      filteredMenuList.assignAll(res.menuItems ?? []);
    } catch (e) {
      log("❌ Error fetching menu list: $e");
      filteredMenuList.clear();
    } finally {
      loading(false);
    }
  }

  void filterByCategory(String categoryId) async {
    selectedCategoryId(categoryId);
    await filteredMenu(categoryId: categoryId);
  }

  void clearFilter() {
    selectedCategoryId('');
    filteredMenuList.assignAll(menuList);
  }

  void getQrResponse() async {
    try {
      loading(true);
      var res = await apiService.getTableInfo(dashboardController.prmData!);
      loading(false);
      qrInfoResponse(res);
      paymentSettings.value = res.paymentSettings;
      isCategoryListRequired = true;
      log("📌 prmData: ${dashboardController.prmData}");
      log("📌 Table Info Response: $res");
      getMenuList();
      orderHistoryController.getOrderHistory();
    } catch (e) {
      loading(false);
      ErrorHandler.handleError(e);
    }
  }

  void getMenuDetails() async {
    try {
      loading(true);
      var res = await apiService.getMenuDetails(menuDetails.value!.id!);
      menuDetails(res);
      loading(false);
    } catch (e) {
      loading(false);
      ErrorHandler.handleError(e);
    }
  }

  void placeOrder() async {
    try {
      Helpers.showLoading();

      // ✅ Debug: Log parent order ID
      log("🔍 Parent Order ID: ${parentOrderId.value}");

      var request = PlaceOrderRequest(
        user: UserInfo(
          name: userNameController.text.trim(),
          mobile: userMobileController.text.trim(),
        ),
        restaurantId: qrInfoResponse.value?.table?.restaurant?.id,
        tableId: qrInfoResponse.value?.table?.id,
        parentOrderId: parentOrderId.value, // ✅ Include parent order ID
        items: menuCartList
            .map((item) => OrderItem(
                  menuItemId: item.id,
                  quantity: item.quantity,
                  variantLabel: item.variant?.label,
                ))
            .toList(),
        specialInstructions: instructionCntr.text.trim(),
      );

      // ✅ Debug: Log the complete request
      log("🔍 Place Order Request: ${placeOrderRequestToJson(request)}");

      await apiService.placeOrder(request);
      Helpers.dismissLoadingWidget();
      Get.back();
      Future.delayed(const Duration(milliseconds: 250), () {
        Get.to(() => const OrderPlacedFullScreen());
      });
      menuCartList.clear();
      menuList.refresh();
      parentOrderId.value = null; // ✅ Clear parent order ID after placing order
      orderHistoryController.getOrderHistory();
    } catch (e) {
      Helpers.dismissLoadingWidget();

      ErrorHandler.handleError(e);
    }
  }

  void onAddPressed(MenuItem menuItem) {
    Get.bottomSheet(SelectItemVariantBottomSheetWidget(
      menuItem: menuItem,
    ));
  }

  void onQuantityChanged(int quantity, String id) {
    if (quantity <= 0) {
      menuCartList.removeWhere((item) => item.id == id);
    } else {
      menuCartList.firstWhere((item) => item.id == id).quantity = quantity;
    }
    menuCartList.refresh();
  }

  RxBool isQuantitySelected(MenuItem menuItem) {
    return (menuCartList.firstWhereOrNull((item) => item.id == menuItem.id) !=
            null)
        .obs;
  }

  void onSearch(String value) {
    searchQuery(value);
    if (value.isEmpty || (value.length >= 3 && loading.value == false)) {
      filteredMenu();
    }
  }

  void resetAllFilters() {
    searchController.clear();
    searchQuery('');
    selectedCategoryId('');
    filteredMenuList.assignAll(menuList);
    selectedVariant.clear();
  }
}
