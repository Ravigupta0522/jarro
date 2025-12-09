import 'dart:developer';
import 'package:vfoods/core/models/response_model/menu/common_menu_res.dart';
import 'package:vfoods/core/models/response_model/menu/menu_cart_item.dart';
import 'package:vfoods/core/models/response_model/user_order/user_menu_response.dart';
import 'package:vfoods/features/admin/orders/admin_order_controller.dart';
import '../../../../core/helpers/exports.dart';
import '../../../../core/models/request_model/users/place_order_request.dart';
import '../../../../core/models/request_model/users/user_menu_request.dart';
import '../../../../core/models/response_model/table/table_response.dart';

class ManualBillController extends GetxController {
  final apiService = DioClient().apiService;

  RxBool loading = true.obs;

  /// TABLE LIST
  RxList<TableModel> tableList = <TableModel>[].obs;
  Rx<TableModel?> selectedTable = Rx<TableModel?>(null);

  /// MENU LIST
  RxList<FoodCategory> foodCategoryList = RxList.empty();
  RxList<MenuItem> menuList = RxList.empty();

  /// CART (CORRECTED)
  RxList<CartMenuItem> cart = RxList<CartMenuItem>.empty();

  bool isCategoryListRequired = false;
  RxString selectedCategoryId = ''.obs;
  RxString searchQuery = ''.obs;

  TextEditingController userNameController = TextEditingController();
  TextEditingController userMobileController = TextEditingController();

  @override
  void onInit() {
    super.onInit();
    getTableList();
  }

  /// FETCH TABLES
  void getTableList() async {
    try {
      loading(true);
      var res = await apiService.getTableList();
      tableList.assignAll(res.tables ?? []);
    } catch (e) {
      ErrorHandler.handleError(e);
    } finally {
      loading(false);
    }
  }

  /// SELECT TABLE
  void setSelectedTable(TableModel table) {
    selectedTable.value = table;
  }

  /// FETCH MENU
  Future<void> getMenuList({String? categoryId}) async {
    try {
      loading(true);
      var res = await apiService.userGetMenu(
        UserMenuRequest(
          restaurantId: selectedTable.value!.restaurantId!,
          categoryId: categoryId,
          isCategoryListRequired: isCategoryListRequired && categoryId == null,
          query: searchQuery.value.isEmpty ? null : searchQuery.value,
        ),
      );

      menuList.assignAll(res.menuItems ?? []);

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

  // ---------------------------------------------------------------------------
  // ⭐⭐ CART SYSTEM (Same as UserOrderController)
  // ---------------------------------------------------------------------------

  /// ADD ITEM (+)
  void addItem(MenuItem item) {
    final existingItem =
        cart.firstWhereOrNull((cartItem) => cartItem.id == item.id);

    if (existingItem != null) {
      existingItem.quantity++;
    } else {
      cart.add(
        CartMenuItem(
          id: item.id,
          name: item.name,
          quantity: 1,
          price: item.variants?.first.price?.toDouble() ?? 0.0,
          variant: item.variants?.first,
          imageUrls: item.imageUrls?.first.toString() != null
              ? [item.imageUrls!.first.toString()]
              : [],
        ),
      );
    }

    cart.refresh();
  }

  /// DECREASE ITEM (–)
  void decreaseItem(MenuItem item) {
    final existingItem =
        cart.firstWhereOrNull((cartItem) => cartItem.id == item.id);

    if (existingItem == null) return;

    if (existingItem.quantity > 1) {
      existingItem.quantity--;
    } else {
      cart.remove(existingItem);
    }

    cart.refresh();
  }

  /// CHECK IF ITEM ADDED
  bool isAdded(MenuItem item) {
    return cart.any((cartItem) => cartItem.id == item.id);
  }

  /// GET QUANTITY
  int getQuantity(MenuItem item) {
    final existingItem =
        cart.firstWhereOrNull((cartItem) => cartItem.id == item.id);
    return existingItem?.quantity ?? 0;
  }

  /// TOTAL AMOUNT
  int get totalAmount {
    int total = 0;

    for (var item in cart) {
      total += (item.price?.toInt() ?? 0) * item.quantity;
    }
    return total;
  }

  // ---------------------------------------------------------------------------
  // ⭐⭐ PLACE ORDER (AUTO DELIVER)
  // ---------------------------------------------------------------------------

  void placeOrder() async {
    try {
      Helpers.showLoading();

      var request = PlaceOrderRequest(
        user: UserInfo(
          name: userNameController.text.trim().isEmpty
              ? "Guest User"
              : userNameController.text.trim(),
          mobile: userMobileController.text.trim().isEmpty
              ? "0000000000"
              : userMobileController.text.trim(),
        ),
        restaurantId: selectedTable.value!.restaurantId!,
        tableId: selectedTable.value!.id,
        items: cart
            .map(
              (item) => OrderItem(
                menuItemId: item.id,
                quantity: item.quantity,
                variantLabel: item.variant?.label,
              ),
            )
            .toList(),
        specialInstructions: "",
      );

      final orderResponse = await apiService.placeOrder(request);

      Helpers.dismissLoadingWidget();

      /// AUTO UPDATE TO DELIVERED
      if (orderResponse.success == true && orderResponse.order?.id != null) {
        await Get.find<AdminOrderController>()
            .updateOrderStatus(orderResponse.order!.id!, OrderStatus.delivered);
      }

      /// CLEAR CART
      cart.clear();
      cart.refresh();
    } catch (e) {
      Helpers.dismissLoadingWidget();
      ErrorHandler.handleError(e);
    }
  }
}
