import 'dart:developer';
import 'package:vfoods/core/models/request_model/manual_billing/manual_billing_req.dart'
    as manual_billing;
import 'package:vfoods/core/models/response_model/admin_order/create_invoice_response.dart'
    as invoice_response;
import 'package:vfoods/core/models/response_model/menu/common_menu_res.dart';
import 'package:vfoods/core/models/response_model/menu/menu_cart_item.dart';
import 'package:vfoods/core/models/response_model/user_order/user_menu_response.dart';
import 'package:vfoods/features/admin/invoice/controller/admin_invoice_controller.dart';
import 'package:vfoods/features/admin/invoice/views/invoice_preview_screen.dart';
import 'package:vfoods/features/admin/orders/admin_order_controller.dart';
import 'package:vfoods/features/admin/orders/views/orders.dart';
import '../../../../core/helpers/exports.dart';
import '../../../../core/models/request_model/users/place_order_request.dart'
    as order_request;
import '../../../../core/models/request_model/users/user_menu_request.dart';
import '../../../../core/models/response_model/table/table_response.dart';

class ManualBillController extends GetxController {
  final apiService = DioClient().apiService;

  RxBool loading = true.obs;

  RxList<TableModel> tableList = <TableModel>[].obs;
  Rx<TableModel?> selectedTable = Rx<TableModel?>(null);
  RxList<FoodCategory> foodCategoryList = RxList.empty();
  RxList<MenuItem> menuList = RxList.empty();
  RxList<CartMenuItem> cart = RxList<CartMenuItem>.empty();
  bool isCategoryListRequired = true; // Set to true to fetch categories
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
    } catch (e, stackTrace) {
      ErrorHandler.handleError(e, stackTrace: stackTrace);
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

      if (categoryId == null && isCategoryListRequired) {
        foodCategoryList.assignAll(res.categories ?? []);
        isCategoryListRequired = false; // Only fetch once
      }
    } catch (e) {
      log("❌ Error fetching menu list: $e");
      menuList.clear();
    } finally {
      loading(false);
    }
  }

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
          categoryId: item.categoryId?.id, // Store categoryId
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

  /// CHANGE VARIANT
  void changeVariant(String itemId, MenuVariants newVariant) {
    final existingItem =
        cart.firstWhereOrNull((cartItem) => cartItem.id == itemId);

    if (existingItem != null) {
      existingItem.variant = newVariant;
      existingItem.price = newVariant.price?.toDouble() ?? 0.0;
      cart.refresh();
    }
  }

  /// TOTAL AMOUNT
  int get totalAmount {
    int total = 0;

    for (var item in cart) {
      total += (item.price.toInt()) * item.quantity;
    }
    return total;
  }

  /// Creates a manual billing order with invoice
  Future<void> createManualBilling() async {
    try {
      Helpers.showLoading();

      var request = manual_billing.ManualBillingRequest(
        user: order_request.UserInfo(
          name: userNameController.text.trim().isEmpty
              ? "Admin"
              : userNameController.text.trim(),
          mobile: userMobileController.text.trim().isEmpty
              ? "0000000000"
              : userMobileController.text.trim(),
        ),
        restaurantId: selectedTable.value!.restaurantId!,
        tableId: selectedTable.value!.id,
        items: cart
            .map(
              (item) => manual_billing.Item(
                menuItemId: item.id,
                quantity: item.quantity,
                variantLabel: item.variant?.label,
              ),
            )
            .toList(),
      );
      final response = await apiService.createManualBilling(request);
      Helpers.dismissLoadingWidget();
      if (response.success == true) {
        Helpers.showSnackBar(
          response.message ?? "Manual billing created successfully",
        );
        cart.clear();
        cart.refresh();
        userNameController.clear();
        userMobileController.clear();

        // Navigate directly to invoice preview screen
        if (response.invoice != null) {
          // Convert ManualBillingResponce.Invoice to CreateInvoicesResponse
          final invoiceResponse = invoice_response.CreateInvoicesResponse(
            message: response.message,
            invoice:
                invoice_response.Invoice.fromJson(response.invoice!.toJson()),
          );

          Get.to(
            () => AdminInvoicePreviewScreen(invoiceResponse: invoiceResponse),
            binding: BindingsBuilder.put(() => AdminInvoiceController()),
          );
        } else {
          // Fallback: Navigate to orders if invoice is not available
          final dashboardController = Get.find<DashboardController>();
          dashboardController.selectedScreen(HomeScreenType.order);

          Get.offAll(
            () => const OrdersScreen(),
            binding: BindingsBuilder.put(() => AdminOrderController()),
          );
        }

        log("✅ Manual Billing Created Successfully");
      } else {
        Helpers.showSnackBar(
          response.message ?? "Failed to create manual billing",
        );
      }
    } catch (e, stackTrace) {
      Helpers.dismissLoadingWidget();
      ErrorHandler.handleError(e, stackTrace: stackTrace);
      log("❌ Error creating manual billing: $e");
    }
  }
}
