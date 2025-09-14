import 'dart:developer';
import 'package:vfoods/core/helpers/exports.dart';
import 'package:vfoods/core/models/request_model/users/place_order_request.dart';
import 'package:vfoods/core/models/request_model/users/user_menu_request.dart';
import 'package:vfoods/core/models/response_model/menu/common_menu_res.dart';
import 'package:vfoods/core/models/response_model/menu/menu_cart_item.dart';
import 'package:vfoods/core/models/response_model/user_order/user_menu_response.dart';
import 'package:vfoods/core/models/response_model/user_order/qr_info_response.dart';
import 'package:vfoods/features/jarro_user/jarro_home/controller/order_history_controller.dart';
import 'package:vfoods/features/jarro_user/jarro_home/widgets/select_variant_bottom_sheet.dart';

class UserOrderController extends GetxController {
  final apiService = DioClient().apiService;
  final DashboardController dashboardController = Get.find();
  Rx<QrInfoResponse?> qrInfoResponse = Rx<QrInfoResponse?>(null);
  RxList<MenuItem> menuList = RxList.empty();
  RxList<CartMenuItem> menuCartList = RxList.empty();
  RxList<FoodCategory> foodCategoryList = RxList.empty();
  Rxn<MenuItem> menuDetails = Rxn<MenuItem>();
  RxString searchQuery = ''.obs;

  RxBool loading = true.obs;
  bool isCategoryListRequired = false;
  TextEditingController userNameController = TextEditingController();
  TextEditingController userMobileController = TextEditingController();
  TextEditingController searchController = TextEditingController();
  final orderHistoryController =
      Get.put(OrderHistoryController(), permanent: true);

  TextEditingController instructionCntr = TextEditingController();
  RxBool updateUI = false.obs;
  RxSet<String> itemAddedOnce = <String>{}.obs;
  @override
  void onReady() {
    super.onReady();
    getQrResponse();
    userMobileController.text = StorageService().userMobile ?? "";
    userNameController.text = StorageService().userFullName ?? "";
  }

  void onQuantityChanged(int quantity, String id) {
    if (quantity <= 0) {
      menuCartList.removeWhere((item) => item.id == id);
    } else {
      menuCartList.firstWhere((item) => item.id == id).quantity = quantity;
    }
    menuCartList.refresh();
  }

  Future<void> getMenuList() async {
    try {
      loading(true);
      var res = await apiService.userGetMenu(
        UserMenuRequest(
          restaurantId: qrInfoResponse.value!.table!.restaurant!.id!,
          isCategoryListRequired: isCategoryListRequired,
          query: searchQuery.value.isEmpty ? null : searchQuery.value,
        ),
      );

      menuList.assignAll(res.menuItems ?? []);
      log("✅ Menu list fetched ${menuList.length} items");
      foodCategoryList.assignAll(res.categories ?? []);
      log("✅ Food category list fetched ${foodCategoryList.length} items");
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
      isCategoryListRequired = true;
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
      var request = PlaceOrderRequest(
        user: UserInfo(
          name: userNameController.text.trim(),
          mobile: userMobileController.text.trim(),
        ),
        restaurantId: qrInfoResponse.value?.table?.restaurant?.id,
        tableId: qrInfoResponse.value?.table?.id,
        items: menuCartList
            .map((item) => OrderItem(
                  menuItemId: item.id,
                  quantity: item.quantity,
                  variantLabel: item.variant?.label,
                ))
            .toList(),
        specialInstructions: instructionCntr.text.trim(),
      );
      await apiService.placeOrder(request);
      Helpers.dismissLoadingWidget();
      Get.back();
      menuCartList.clear();
      menuList.refresh();
      orderHistoryController.startOrderPolling();
    } catch (e) {
      Helpers.dismissLoadingWidget();

      ErrorHandler.handleError(e);
    }
  }

  void onAddPressed(MenuItem menuItem) {
    menuCartList.add(CartMenuItem(
      id: menuItem.id,
      name: menuItem.name,
      description: menuItem.description,
      imageUrls: menuItem.imageUrls,
      quantity: 1,
      price: menuItem.variants!.first.price!,
      preparationTime: menuItem.preparationTime!,
    ));

    Get.bottomSheet(Container(
      color: AppColors.white,
      child: SelectItemVariantBottomSheetWidget(
        menuItem: menuItem,
      ),
    ));
  }

  RxBool isQuantitySelected(MenuItem menuItem) {
    return (menuCartList.firstWhereOrNull((item) => item.id == menuItem.id) !=
            null)
        .obs;
  }

  void onSearch(String value) {
    searchQuery(value);

    if (value.isEmpty || (value.length >= 3 && loading.value == false)) {
      getMenuList();
    }
  }

  void onAddPressedWithVariant({
    required MenuItem menuItem,
    required MenuItemVariant variant,
    required int quantity,
  }) {
    // Check if item+variant already exists in cart
    final existingIndex = menuCartList.indexWhere(
      (item) =>
          item.id == menuItem.id && item.selectedVariant?.id == variant.id,
    );

    if (existingIndex != -1) {
      // Increment quantity if already in cart
      menuCartList[existingIndex].quantity += quantity;
      menuCartList.refresh();
    } else {
      // Add new item to cart with selected variant
      final cartItem = MenuItem(
        id: menuItem.id,
        name: menuItem.name,
        imageUrls: menuItem.imageUrls,
        description: menuItem.description,
        preparationTime: menuItem.preparationTime,
        price: variant.price,
        selectedVariant: variant,
        quantity: quantity,
      );
      menuCartList.add(cartItem);
    }
  }
}
