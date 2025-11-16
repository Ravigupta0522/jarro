import 'dart:developer';

import 'package:vfoods/core/models/response_model/menu/common_menu_res.dart';
import 'package:vfoods/core/models/response_model/user_order/user_menu_response.dart';

import '../../../../core/helpers/exports.dart';
import '../../../../core/models/request_model/users/user_menu_request.dart';
import '../../../../core/models/response_model/table/table_response.dart';

class ManualBillController extends GetxController {
  final apiService = DioClient().apiService;
  RxBool loading = true.obs;
  RxList<TableModel> tableList = <TableModel>[].obs;
  Rx<TableModel?> selectedTable = Rx<TableModel?>(null);
  RxList<FoodCategory> foodCategoryList = RxList.empty();
  RxMap<String, dynamic> cart = <String, dynamic>{}.obs;
  RxList<MenuItem> menuList = RxList.empty();
  bool isCategoryListRequired = false;
  RxString selectedCategoryId = ''.obs;
  RxString searchQuery = ''.obs;

  @override
  void onInit() {
    super.onInit();
    getTableList();
  }

  void getTableList() async {
    try {
      loading.value = true;
      var res = await apiService.getTableList();
      tableList.assignAll(res.tables ?? []);
    } catch (e) {
      ErrorHandler.handleError(e);
    } finally {
      loading.value = false;
    }
  }

  void setSelectedTable(TableModel table) {
    selectedTable.value = table;
  }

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

  void addItem(MenuItem item) {
    final key = item.id ?? '';
    if (key.isEmpty) return; // Prevent using empty/null id as key
    if (cart.containsKey(key)) {
      cart[key]["qty"] += 1;
    } else {
      cart[key] = {
        "item": item,
        "qty": 1,
      };
    }
    cart.refresh();
  }

  void decreaseItem(MenuItem item) {
    final key = item.id ?? '';
    if (key.isEmpty || !cart.containsKey(key))
      return; // Handle empty/null id gracefully
    if (cart[key]["qty"] == 1) {
      cart.remove(key);
    } else {
      cart[key]["qty"] -= 1;
    }
    cart.refresh();
  }

  /// TOTAL
  int get totalAmount {
    int total = 0;
    cart.forEach((key, value) {
      final item = value["item"] as MenuItem;
      final qty = value["qty"] as int;

      final price = item.variants?.first.price?.toInt() ?? 0;

      total += (price * qty);
    });
    return total;
  }
}
