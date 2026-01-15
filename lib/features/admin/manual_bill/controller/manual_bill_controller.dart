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
import 'package:vfoods/features/admin/orders/controller/admin_order_controller.dart';
import 'package:vfoods/features/admin/orders/orders.dart';
import '../../../../core/helpers/exports.dart';
import '../../../../core/models/request_model/users/place_order_request.dart'
    as order_request;
import '../../../../core/models/response_model/table/table_response.dart';
import 'package:vfoods/core/models/response_model/settings/payment_gst_response.dart'
    as payment_settings;
import 'package:dio/dio.dart' as dio;

class ManualBillController extends GetxController {
  final apiService = DioClient().apiService;

  RxBool loading = true.obs;

  RxList<TableModel> tableList = <TableModel>[].obs;
  Rx<TableModel?> selectedTable = Rx<TableModel?>(null);
  RxList<FoodCategory> foodCategoryList = RxList.empty();
  RxList<MenuItem> menuList = RxList.empty();
  RxList<MenuItem> allMenuItems = RxList.empty();
  RxMap<String, int> categoryCounts = RxMap<String, int>();
  RxList<CartMenuItem> cart = RxList<CartMenuItem>.empty();
  bool isCategoryListRequired = true;
  RxString selectedCategoryId = ''.obs;
  RxString searchQuery = ''.obs;
  RxInt totalMenuItemCount = 0.obs;
  TextEditingController userNameController = TextEditingController();
  TextEditingController userMobileController = TextEditingController();

  // Billing & Charges
  RxList<payment_settings.Charge> chargesList = <payment_settings.Charge>[].obs;
  TextEditingController discountController = TextEditingController();
  RxDouble discountValue = 0.0.obs;
  RxString discountType = 'amount'.obs;
  RxString paymentMethod = 'Cash'.obs;

  @override
  void onInit() {
    super.onInit();
    getTableList();
    fetchPaymentSettings();

    discountController.addListener(() {
      final value = double.tryParse(discountController.text) ?? 0.0;
      discountValue.value = value;
    });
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

  void setSelectedTable(TableModel table) {
    selectedTable.value = table;
    getMenuList();
  }

  Future<void> getMenuList({String? categoryId}) async {
    try {
      loading(true);
      var res = await apiService.getMenuList(
        page: 1,
        limit: 1000,
        categoryId: categoryId,
        isAvailable: true,
        query: searchQuery.value.isEmpty ? null : searchQuery.value,
      );
      menuList.assignAll(res.menuItems ?? []);
      if (categoryId == null && searchQuery.value.isEmpty) {
        allMenuItems.assignAll(res.menuItems ?? []);
        totalMenuItemCount(res.totalItems ?? 0);
        categoryCounts.clear();
        for (var item in allMenuItems) {
          final catId = item.categoryId?.id;
          if (catId != null) {
            categoryCounts[catId] = (categoryCounts[catId] ?? 0) + 1;
          }
        }
        categoryCounts.refresh();
      }
      if (categoryId == null && isCategoryListRequired) {
        isCategoryListRequired = false;
        await getCategoryList();
      }
    } catch (e) {
      log("❌ Error fetching menu list: $e");
      menuList.clear();
    } finally {
      loading(false);
    }
  }

  Future<void> getCategoryList() async {
    try {
      var res = await apiService.getCategoryList();

      foodCategoryList.assignAll(
        res.categories
                ?.map((cat) => FoodCategory(
                      id: cat.id,
                      name: cat.name,
                      imageUrl: cat.imageUrl,
                    ))
                .toList() ??
            [],
      );
    } catch (e) {
      log("❌ Error fetching categories: $e");
    }
  }

  Future<void> fetchPaymentSettings() async {
    try {
      var res = await apiService.getPaymentGST();
      if (res.settings != null &&
          res.settings!.charges != null &&
          res.settings!.charges!.isNotEmpty) {
        chargesList.assignAll(res.settings!.charges!);
      }
    } catch (e) {
      if (e is dio.DioException && e.response?.statusCode == 404) {
        return;
      }
      log("❌ Error fetching payment settings: $e");
    }
  }

  void addItem(MenuItem item) {
    // Check for existing item with same id AND variant
    // Safely get first variant, or null if list is empty/null
    final firstVariant =
        (item.variants?.isNotEmpty == true) ? item.variants!.first : null;
    final variantLabel = firstVariant?.label;

    final existingItem = cart.firstWhereOrNull(
      (cartItem) =>
          cartItem.id == item.id && cartItem.variant?.label == variantLabel,
    );

    if (existingItem != null) {
      existingItem.quantity++;
    } else {
      cart.add(
        CartMenuItem(
          id: item.id,
          name: item.name,
          quantity: 1,
          price: firstVariant?.price?.toDouble() ?? 0.0,
          variant: firstVariant,
          categoryId: item.categoryId?.id,
          imageUrls: item.imageUrls?.isNotEmpty == true
              ? [item.imageUrls!.first.toString()]
              : [],
        ),
      );
    }

    cart.refresh();
  }

  void decreaseItem(MenuItem item) {
    // Check for existing item with same id AND variant
    // Safely get first variant, or null if list is empty/null
    final firstVariant =
        (item.variants?.isNotEmpty == true) ? item.variants!.first : null;
    final variantLabel = firstVariant?.label;

    final existingItem = cart.firstWhereOrNull(
      (cartItem) =>
          cartItem.id == item.id && cartItem.variant?.label == variantLabel,
    );

    if (existingItem == null) return;

    if (existingItem.quantity > 1) {
      existingItem.quantity--;
    } else {
      cart.remove(existingItem);
    }

    cart.refresh();
  }

  bool isAdded(MenuItem item) {
    final firstVariant =
        (item.variants?.isNotEmpty == true) ? item.variants!.first : null;
    final variantLabel = firstVariant?.label;
    return cart.any(
      (cartItem) =>
          cartItem.id == item.id && cartItem.variant?.label == variantLabel,
    );
  }

  int getQuantity(MenuItem item) {
    final firstVariant =
        (item.variants?.isNotEmpty == true) ? item.variants!.first : null;
    final variantLabel = firstVariant?.label;
    final existingItem = cart.firstWhereOrNull(
      (cartItem) =>
          cartItem.id == item.id && cartItem.variant?.label == variantLabel,
    );
    return existingItem?.quantity ?? 0;
  }

  void changeVariant(String itemId, MenuVariants newVariant) {
    final existingItem =
        cart.firstWhereOrNull((cartItem) => cartItem.id == itemId);

    if (existingItem != null) {
      existingItem.variant = newVariant;
      existingItem.price = newVariant.price?.toDouble() ?? 0.0;
      cart.refresh();
    }
  }

  double get itemTotal {
    double total = 0;
    for (var item in cart) {
      total += (item.price * item.quantity);
    }
    return total;
  }

  double get taxTotal {
    // Skip calculation if no charges available
    if (chargesList.isEmpty) return 0.0;

    double totalTax = 0;
    for (var charge in chargesList) {
      if (charge.isActive == true) {
        if (charge.type == 'percentage') {
          totalTax += (itemTotal * (charge.value ?? 0) / 100);
        } else {
          totalTax += (charge.value ?? 0);
        }
      }
    }
    return totalTax;
  }

  double get calculatedDiscount {
    if (discountType.value == 'percentage') {
      return (itemTotal * discountValue.value / 100);
    } else {
      return discountValue.value;
    }
  }

  double get grandTotal {
    return (itemTotal + taxTotal - calculatedDiscount)
        .clamp(0.0, double.infinity);
  }

  int get totalAmount => grandTotal.toInt();
  int get totalItemAmount => itemTotal.toInt();

  void selectCategory(String? categoryId, String categoryName) {
    if (selectedCategoryId.value == categoryId) {
      selectedCategoryId.value = '';
      getMenuList();
    } else {
      selectedCategoryId.value = categoryId ?? '';
      getMenuList(
        categoryId: categoryId?.isEmpty == true ? null : categoryId,
      );
    }
  }

  void onSearchChanged(String query) {
    searchQuery.value = query;
    getMenuList();
  }

  void resetFilters() {
    selectedCategoryId.value = '';
    searchQuery.value = '';
  }

  void showVariantSelection(MenuItem item, MenuVariants? currentVariant) {
    Get.bottomSheet(
      Container(
        decoration: const BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
        ),
        padding: const EdgeInsets.all(20),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text(
                  "Select Variant",
                  style: f18BoldBlack,
                ),
                IconButton(
                  onPressed: () => Get.back(),
                  icon: const Icon(Icons.close),
                ),
              ],
            ),
            verticalSpace10,
            Text(
              item.name ?? "",
              style: f16RegularGrey,
            ),
            verticalSpace20,
            ...?item.variants?.map((variant) {
              final isSelected = currentVariant?.label == variant.label;

              return GestureDetector(
                onTap: () {
                  // Check if this specific variant is already in cart
                  final cartItem = cart.firstWhereOrNull(
                    (c) => c.id == item.id && c.variant?.label == variant.label,
                  );

                  if (cartItem != null) {
                    // If exact variant exists, just increment quantity
                    cartItem.quantity++;
                    cart.refresh();
                  } else {
                    // Add new item with selected variant
                    addItem(
                      MenuItem(
                        id: item.id,
                        name: item.name,
                        imageUrls: item.imageUrls,
                        variants: [variant],
                        categoryId: item.categoryId,
                      ),
                    );
                  }

                  Get.back();
                },
                child: Container(
                  margin: const EdgeInsets.only(bottom: 12),
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: isSelected
                        ? AppColors.primary.withOpacity(0.1)
                        : Colors.grey.shade50,
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(
                      color:
                          isSelected ? AppColors.primary : Colors.grey.shade300,
                      width: isSelected ? 2 : 1,
                    ),
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            variant.label?.capitalizeFirstLetter() ?? "",
                            style: f16BoldBlack.copyWith(
                              color:
                                  isSelected ? AppColors.primary : Colors.black,
                            ),
                          ),
                          if (variant.quantityDesc != null)
                            Text(
                              variant.quantityDesc!,
                              style: f12RegularGrey,
                            ),
                        ],
                      ),
                      Row(
                        children: [
                          Text(
                            "₹${variant.price?.toInt() ?? 0}",
                            style: f16BoldPrimary,
                          ),
                          if (isSelected)
                            const Padding(
                              padding: EdgeInsets.only(left: 8),
                              child: Icon(
                                Icons.check_circle,
                                color: AppColors.primary,
                                size: 24,
                              ),
                            ),
                        ],
                      ),
                    ],
                  ),
                ),
              );
            }),
          ],
        ),
      ),
      isScrollControlled: true,
    );
  }

  void onAddButtonPressed(MenuItem item) {
    if (item.variants != null && item.variants!.length > 1) {
      showVariantSelection(item, item.variants?.first);
    } else {
      addItem(item);
    }
  }

  void onVariantChipPressed(MenuItem item, MenuVariants? selectedVariant) {
    if (item.variants != null && item.variants!.length > 1) {
      showVariantSelection(item, selectedVariant);
    }
  }

  void onCartVariantChange(CartMenuItem cartItem) {
    final menuItem = menuList.firstWhereOrNull(
      (m) => m.id == cartItem.id,
    );
    if (menuItem != null &&
        menuItem.variants != null &&
        menuItem.variants!.length > 1) {
      showVariantSelection(menuItem, cartItem.variant);
    }
  }

  void onProceedToBill() {
    createManualBilling();
  }

  /// Creates a manual billing order with invoice
  Future<void> createManualBilling() async {
    try {
      Helpers.showLoading();

      // Capture current state values before they are cleared/modified
      final currentItemTotal = itemTotal;
      final currentCalculatedDiscount = calculatedDiscount;
      final currentGrandTotal = grandTotal;
      // create a deep copy or list copy of active charges if needed,
      // though chargesList itself likely doesn't change, we should be safe using it directly
      // if we iterate it. But for consistency, let's just use it inside the loop.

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
        discount: discountValue.value,
        discountType: discountType.value,
        paymentMethod: paymentMethod.value,
      );
      final response = await apiService.createManualBilling(request);
      Helpers.dismissLoadingWidget();
      if (response.success == true) {
        // Navigate directly to invoice preview screen
        if (response.invoice != null) {
          // Convert ManualBillingResponce.Invoice to CreateInvoicesResponse
          final invoiceResponse = invoice_response.CreateInvoicesResponse(
            message: response.message,
            invoice:
                invoice_response.Invoice.fromJson(response.invoice!.toJson()),
          );

          // Manually populate charges ALWAYS (ignoring API response charges as per request)
          // Use captured values (currentItemTotal, currentCalculatedDiscount, etc.)
          if (invoiceResponse.invoice != null) {
            List<invoice_response.AppliedCharge> appliedCharges = [];
            for (var charge in chargesList) {
              if (charge.isActive == true) {
                double amount = 0;
                if (charge.type == 'percentage') {
                  amount = (currentItemTotal * (charge.value ?? 0) / 100);
                } else {
                  amount = (charge.value?.toDouble() ?? 0);
                }
                appliedCharges.add(invoice_response.AppliedCharge(
                  name: charge.name,
                  type: charge.type,
                  value: charge.value,
                  amount: amount,
                ));
              }
            }

            invoiceResponse.invoice!.charges = invoice_response.Charges(
              subTotal: currentItemTotal,
              appliedCharges: appliedCharges,
              discount: currentCalculatedDiscount,
              grandTotal: currentGrandTotal,
            );
          }

          // Clear cart and controllers AFTER capturing data and preparing response
          cart.clear();
          cart.refresh();
          userNameController.clear();
          userMobileController.clear();

          Get.to(
            () => AdminInvoicePreviewScreen(invoiceResponse: invoiceResponse),
            binding: BindingsBuilder.put(() => AdminInvoiceController()),
          );
        } else {
          // If no invoice, just clear and go back
          cart.clear();
          cart.refresh();
          userNameController.clear();
          userMobileController.clear();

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
