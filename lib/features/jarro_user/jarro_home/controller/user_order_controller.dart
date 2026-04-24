import 'dart:developer';
import 'package:vfoods/core/helpers/exports.dart';
import 'package:vfoods/services/local_db_service.dart';
import 'package:vfoods/core/models/request_model/users/place_order_request.dart';
import 'package:dio/dio.dart';
import 'package:vfoods/core/models/request_model/users/user_menu_request.dart';
import 'package:vfoods/core/models/response_model/menu/common_menu_res.dart';
import 'package:vfoods/core/models/response_model/menu/menu_cart_item.dart';
import 'package:vfoods/core/models/response_model/user_order/user_menu_response.dart';
import 'package:vfoods/core/models/response_model/user_order/qr_info_response.dart';

import 'package:vfoods/features/jarro_user/jarro_home/controller/order_history_controller.dart';
import 'package:vfoods/features/jarro_user/jarro_home/widgets/select_variant_bottom_sheet.dart';
import 'package:vfoods/features/jarro_user/jarro_home/widgets/unavailable_items_dialog.dart';
import 'package:vfoods/features/notifications/controllers/notification_controller.dart';

class UserOrderController extends GetxController with WidgetsBindingObserver {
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
  void onInit() {
    super.onInit();
    // Initialize Socket Service
    Get.put(UserSocketService());
    // Add app lifecycle observer
    WidgetsBinding.instance.addObserver(this);
  }

  @override
  void onReady() {
    super.onReady();
    getQrResponse();
    _checkAndSetParentOrderId();
    _autoConnectSocket();
  }

  void _autoConnectSocket() {
    final storage = GetStorage();
    final storedName = storage.read('user_name');
    final storedMobile = storage.read('user_mobile');

    if (storedName != null && storedMobile != null) {
      userNameController.text = storedName;
      userMobileController.text = storedMobile;

      if (Get.isRegistered<UserSocketService>()) {
        Get.find<UserSocketService>().ensureConnection(
          mobile: storedMobile,
          name: storedName,
        );
      }
    }
  }

  @override
  void onClose() {
    // Remove app lifecycle observer
    WidgetsBinding.instance.removeObserver(this);
    super.onClose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    super.didChangeAppLifecycleState(state);
    log('📱 App lifecycle changed: $state');

    if (state == AppLifecycleState.resumed) {
      // User returned to app - refresh everything
      log('🔄 User returned to app, refreshing data...');
      _refreshOnResume();
    }
  }

  /// Refresh data when user returns to app
  Future<void> _refreshOnResume() async {
    try {
      // Refresh order history
      if (qrInfoResponse.value?.table?.restaurant?.id != null) {
        await orderHistoryController.getOrderHistory(
          isFirstTime: true,
          restaurantId: qrInfoResponse.value!.table!.restaurant!.id,
        );
      }

      // Reconnect socket if needed
      if (Get.isRegistered<UserSocketService>()) {
        final socketService = Get.find<UserSocketService>();
        if (userMobileController.text.isNotEmpty &&
            userNameController.text.isNotEmpty) {
          socketService.ensureConnection(
            mobile: userMobileController.text,
            name: userNameController.text,
          );
        }
      }

      // Check and update parent order ID
      _checkAndSetParentOrderId();

      log('✅ Data refreshed successfully');
    } catch (e) {
      log('❌ Error refreshing data on resume: $e');
    }
  }

  /// Automatically set parent order ID if there's an active order
  void _checkAndSetParentOrderId() {
    if (orderHistoryController.isAnyOrderPending) {
      final activeOrder = orderHistoryController.orderHistory.firstWhereOrNull(
        (order) =>
            order.status == OrderStatus.pending ||
            order.status == OrderStatus.preparing ||
            order.status == OrderStatus.ready,
      );
      if (activeOrder != null) {
        final correctParentOrderId =
            activeOrder.parentOrderId ?? activeOrder.id;
        parentOrderId.value = correctParentOrderId;
        parentOrderId.refresh(); // Force update for Android web
        log("🔄 Auto-detected active order, set parent order ID: ${parentOrderId.value}");
      } else {
        // No active orders found, clear parent order ID
        parentOrderId.value = null;
        parentOrderId.refresh(); // Force update for Android web
        log("🔄 No active orders, cleared parent order ID");
      }
    } else {
      // No pending orders at all, clear parent order ID
      parentOrderId.value = null;
      parentOrderId.refresh(); // Force update for Android web
      log("🔄 No pending orders, cleared parent order ID");
    }
  }

  Future<void> getMenuList({String? categoryId}) async {
    final syncController = Get.find<SyncController>();
    try {
      loading(true);
      final restaurantId = qrInfoResponse.value?.table?.restaurant?.id;
      if (restaurantId == null) return;

      // 1. Try loading from local database first
      if (searchQuery.value.isEmpty) {
        final localData = await LocalDatabaseService.instance.getUserMenu(
          restaurantId,
          categoryId: categoryId,
        );
        if (localData != null) {
          final res = UserMenuResponse.fromJson(localData);
          menuList.assignAll(res.menuItems ?? []);
          filteredMenuList.assignAll(res.menuItems ?? []);
          if (categoryId == null) {
            foodCategoryList.assignAll(res.categories ?? []);
          }
          syncController.setStatus(SyncStatus.partiallySynced);
          loading(false);
        }
      }

      // 2. Fetch from API
      if (syncController.isOnline) {
        syncController.setStatus(SyncStatus.syncing);
        var res = await apiService.userGetMenu(
          UserMenuRequest(
            restaurantId: restaurantId,
            categoryId: categoryId,
            isCategoryListRequired:
                isCategoryListRequired && categoryId == null,
            query: searchQuery.value.isEmpty ? null : searchQuery.value,
          ),
        );

        menuList.assignAll(res.menuItems ?? []);
        filteredMenuList.assignAll(res.menuItems ?? []);
        if (categoryId == null) {
          foodCategoryList.assignAll(res.categories ?? []);
        }

        // 3. Save to local database
        if (searchQuery.value.isEmpty) {
          await LocalDatabaseService.instance.saveUserMenu(
            res.toJson(),
            restaurantId,
            categoryId: categoryId,
          );
        }
        syncController.setStatus(SyncStatus.synced);
      }
    } catch (e) {
      log("❌ Error fetching menu list: $e");
      syncController.setStatus(SyncStatus.offline);
      if (menuList.isEmpty) menuList.clear();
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
    if (selectedCategoryId.value == categoryId) {
      selectedCategoryId('');
    } else {
      selectedCategoryId(categoryId);
    }
    await filteredMenu(
        categoryId:
            selectedCategoryId.value.isEmpty ? null : selectedCategoryId.value);
  }

  void clearFilter() {
    selectedCategoryId('');
    filteredMenuList.assignAll(menuList);
  }

  void getQrResponse() async {
    final syncController = Get.find<SyncController>();
    try {
      loading(true);
      final prmData = dashboardController.prmData!;

      // 1. Try loading from local database first
      final localData = await LocalDatabaseService.instance.getQrInfo(prmData);
      if (localData != null) {
        final res = QrInfoResponse.fromJson(localData);
        _handleQrResponse(res);
        syncController.setStatus(SyncStatus.partiallySynced);
        loading(false);
      }

      // 2. Fetch from API
      if (syncController.isOnline) {
        syncController.setStatus(SyncStatus.syncing);
        var res = await apiService.getTableInfo(prmData);
        _handleQrResponse(res);

        // 3. Save to local database
        await LocalDatabaseService.instance.saveQrInfo(res.toJson(), prmData);
        syncController.setStatus(SyncStatus.synced);
      }
    } catch (e, stackTrace) {
      loading(false);
      syncController.setStatus(SyncStatus.offline);
      ErrorHandler.handleError(e, stackTrace: stackTrace);
    }
  }

  void _handleQrResponse(QrInfoResponse res) async {
    qrInfoResponse(res);
    paymentSettings.value = res.paymentSettings;
    isCategoryListRequired = true;
    getMenuList();
    await orderHistoryController.getOrderHistory(
        isFirstTime: true, restaurantId: res.table?.restaurant?.id);
    _checkAndSetParentOrderId();

    // Show table charge dialog if price per hour exists
    if (res.table?.pricePerHour != null && res.table!.pricePerHour! > 0) {
      _showTableChargeDialog(res.table!.pricePerHour!);
    }
  }

  void _showTableChargeDialog(double pricePerHour) {
    Get.dialog(
      AlertDialog(
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(20),
        ),
        title: Row(
          children: [
            const Icon(Icons.info_outline, color: AppColors.primary, size: 28),
            horizontalSpace10,
            const Expanded(
              child: Text(
                'Table Charges Apply',
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                  color: AppColors.primary,
                ),
              ),
            ),
          ],
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'This table has an hourly charge of:',
              style: TextStyle(
                fontSize: 14,
                color: Colors.grey[700],
              ),
            ),
            verticalSpace10,
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
              decoration: BoxDecoration(
                color: AppColors.primary.withOpacity(0.1),
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: AppColors.primary.withOpacity(0.3)),
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Icon(Icons.currency_rupee,
                      color: AppColors.primary, size: 24),
                  Text(
                    pricePerHour.toStringAsFixed(0),
                    style: const TextStyle(
                      fontSize: 24,
                      fontWeight: FontWeight.bold,
                      color: AppColors.primary,
                    ),
                  ),
                  Text(
                    ' / hour',
                    style: TextStyle(
                      fontSize: 16,
                      color: Colors.grey[600],
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ],
              ),
            ),
            verticalSpace15,
            Text(
              'Please note that this charge will be added to your final bill based on your table usage time.',
              style: TextStyle(
                fontSize: 13,
                color: Colors.grey[600],
                height: 1.4,
              ),
              textAlign: TextAlign.center,
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Get.back(),
            style: TextButton.styleFrom(
              padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
              backgroundColor: AppColors.primary,
            ),
            child: const Text(
              'Got it!',
              style: TextStyle(
                color: Colors.white,
                fontWeight: FontWeight.w600,
                fontSize: 15,
              ),
            ),
          ),
        ],
        actionsPadding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
      ),
      barrierDismissible: false,
    );
  }

  void getMenuDetails() async {
    try {
      loading(true);
      var res = await apiService.getMenuDetails(menuDetails.value!.id!);
      menuDetails(res);
      loading(false);
    } catch (e, stackTrace) {
      loading(false);
      ErrorHandler.handleError(e, stackTrace: stackTrace);
    }
  }

  Future<List<CartMenuItem>> getUnavailableCartItems() async {
    List<CartMenuItem> foundUnavailable = [];

    // Check all items in parallel to speed up
    await Future.wait(menuCartList.map((cartItem) async {
      try {
        final menuItem = await apiService.getMenuDetails(cartItem.id!);
        if (menuItem.isAvailable == false) {
          foundUnavailable.add(cartItem);
        }
      } catch (e) {
        log("Error checking availability for ${cartItem.name}: $e");
        foundUnavailable.add(cartItem);
      }
    }));
    return foundUnavailable;
  }

  void placeOrder() async {
    try {
      if (menuCartList.isEmpty) return;
      Helpers.showLoading();

      // Check availability before placing order
      List<CartMenuItem> unavailableItems = await getUnavailableCartItems();

      if (unavailableItems.isNotEmpty) {
        Helpers.dismissLoadingWidget(); // Dismiss loading first

        // Show dialog for unavailable items
        final rxUnavailableList = unavailableItems.obs;
        Get.dialog(
          UnavailableItemsDialog(
            unavailableItems: rxUnavailableList,
            onRemoveItem: (item) {
              menuCartList.removeWhere((element) => element.id == item.id);
              rxUnavailableList.remove(item);
              menuCartList.refresh();
              updateUI.toggle();
              if (rxUnavailableList.isEmpty) {
                Get.back(); // Close dialog
              }
            },
            onRemoveAll: () {
              for (var item in rxUnavailableList) {
                menuCartList.removeWhere((element) => element.id == item.id);
              }
              menuCartList.refresh();
              updateUI.toggle();
              Get.back();
              Helpers.showSnackBar(
                  "Unavailable items removed. Please review your cart.");
            },
          ),
          barrierDismissible: false,
        );
        return;
      }

      // Auto-set parent order ID if there's an active order
      if (parentOrderId.value == null &&
          orderHistoryController.isAnyOrderPending) {
        final activeOrder =
            orderHistoryController.orderHistory.firstWhereOrNull(
          (order) =>
              order.status == OrderStatus.pending ||
              order.status == OrderStatus.preparing ||
              order.status == OrderStatus.ready,
        );
        if (activeOrder != null) {
          // Use the parent order ID if it exists, otherwise use the order ID itself
          parentOrderId.value = activeOrder.parentOrderId ?? activeOrder.id;
          parentOrderId.refresh(); // Force update for Android web
          log("🔄 Auto-set parent order ID: ${parentOrderId.value}");
        } else {
          // No active orders, ensure parent order ID is null
          parentOrderId.value = null;
          parentOrderId.refresh(); // Force update for Android web
          log("🔄 No active orders in placeOrder, cleared parent order ID");
        }
      } else if (!orderHistoryController.isAnyOrderPending) {
        // No pending orders at all, clear parent order ID
        parentOrderId.value = null;
        parentOrderId.refresh(); // Force update for Android web
        log("🔄 No pending orders in placeOrder, cleared parent order ID");
      }

      log("🔍 Parent Order ID: ${parentOrderId.value}");

      var request = PlaceOrderRequest(
        user: UserInfo(
          name: userNameController.text.trim(),
          mobile: userMobileController.text.trim(),
        ),
        restaurantId: qrInfoResponse.value?.table?.restaurant?.id,
        tableId: qrInfoResponse.value?.table?.id,
        parentOrderId: parentOrderId.value,
        items: menuCartList
            .map((item) => OrderItem(
                  menuItemId: item.id,
                  quantity: item.quantity,
                  variantLabel: item.variant?.label,
                ))
            .toList(),
        specialInstructions: instructionCntr.text.trim(),
      );

      log("🔍 Place Order Request: ${placeOrderRequestToJson(request)}");

      var response = await apiService.placeOrder(request);
      Helpers.dismissLoadingWidget();
      Get.back();

      // Show feedback dialog only for first-time orders (not for additional items)
      if (parentOrderId.value == null) {
        // Future.delayed(const Duration(milliseconds: 500), () {
        //   FeedbackDialog.show(orderId: response.order?.id);
        // });
        // Set parent order ID for future orders
        parentOrderId.value = response.order?.id;
        parentOrderId.refresh();
      }

      menuCartList.clear();

      // Navigate back to the previous screen (menu screen)
      Get.back();
      menuList.refresh();
      orderHistoryController.getOrderHistory(
          restaurantId: qrInfoResponse.value?.table?.restaurant?.id);

      // Save user details to local storage
      final storage = GetStorage();
      storage.write('user_name', userNameController.text.trim());
      storage.write('user_mobile', userMobileController.text.trim());

      // Connect to socket
      if (Get.isRegistered<UserSocketService>()) {
        Get.find<UserSocketService>().ensureConnection(
          mobile: userMobileController.text.trim(),
          name: userNameController.text.trim(),
        );
      }

      // Refresh Notifications
      if (Get.isRegistered<NotificationController>()) {
        Get.find<NotificationController>().refreshAll();
      }
    } catch (e, stackTrace) {
      Helpers.dismissLoadingWidget();

      // Handle 400 Bad Request for unavailable items
      if (e is DioException && e.response?.statusCode == 400) {
        final data = e.response?.data;
        if (data != null &&
            (data['message']
                    .toString()
                    .toLowerCase()
                    .contains('out of stock') ||
                data['unavailableItems'] != null)) {
          List<CartMenuItem> foundUnavailable = [];

          if (data['unavailableItems'] != null) {
            final List<dynamic> unavailableList = data['unavailableItems'];
            for (var uItem in unavailableList) {
              var cartItem = menuCartList
                  .firstWhereOrNull((c) => c.id == uItem['menuItemId']);
              if (cartItem != null) {
                foundUnavailable.add(cartItem);
              }
            }
          }

          if (foundUnavailable.isNotEmpty) {
            // Show the existing dialog
            final rxUnavailableList = foundUnavailable.obs;
            Get.dialog(
              UnavailableItemsDialog(
                unavailableItems: rxUnavailableList,
                onRemoveItem: (item) {
                  menuCartList.removeWhere((element) => element.id == item.id);
                  rxUnavailableList.remove(item);
                  menuCartList.refresh();
                  updateUI.toggle();
                  if (rxUnavailableList.isEmpty) {
                    Get.back(); // Close dialog
                  }
                },
                onRemoveAll: () {
                  for (var item in rxUnavailableList) {
                    menuCartList
                        .removeWhere((element) => element.id == item.id);
                  }
                  menuCartList.refresh();
                  updateUI.toggle();
                  Get.back();
                  Helpers.showSnackBar(
                      "Unavailable items removed. Please review your cart.");
                },
              ),
              barrierDismissible: false,
            );
            return;
          } else {
            // Fallback if we can't identify specific items but message says out of stock
            Helpers.showSnackBar(
                data['message'] ?? "Some items are out of stock.");
            return;
          }
        }
      }

      ErrorHandler.handleError(e, stackTrace: stackTrace);
    }
  }

  void onAddPressed(MenuItem menuItem) {
    // Ensure parent order ID is set if there's an active order
    _checkAndSetParentOrderId();

    // Check if item has variants
    if (menuItem.variants == null || menuItem.variants!.isEmpty) {
      log("⚠️ No variants available for ${menuItem.name}");
      return;
    }

    // If only one variant exists, add directly to cart
    if (menuItem.variants!.length == 1) {
      final variant = menuItem.variants!.first;
      menuCartList.add(CartMenuItem(
        id: menuItem.id,
        name: menuItem.name,
        description: menuItem.description,
        imageUrls: menuItem.imageUrls,
        quantity: 1,
        price: variant.price!,
        variant: variant,
        preparationTime: menuItem.preparationTime ?? 0,
      ));
      menuCartList.refresh();
      updateUI.toggle();
      log("✅ Added ${menuItem.name} with single variant: ${variant.label}");
      return;
    }

    // If multiple variants exist, show bottom sheet for selection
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

  void updateCartItemVariant(CartMenuItem cartItem, MenuVariants newVariant) {
    final index = menuCartList.indexWhere((item) => item.id == cartItem.id);
    if (index != -1) {
      menuCartList[index].variant = newVariant;
      menuCartList[index].price = newVariant.price!;
      menuCartList.refresh();
      updateUI.toggle();
      log("✅ Updated variant for ${cartItem.name} to ${newVariant.label}");
    }
  }

  void openVariantSheetForCartItem(CartMenuItem cartItem) {
    // Find the original menu item to get all variants
    final menuItem =
        menuList.firstWhereOrNull((item) => item.id == cartItem.id);
    if (menuItem == null ||
        menuItem.variants == null ||
        menuItem.variants!.length <= 1) {
      log("⚠️ Cannot change variant - menu item not found or has no multiple variants");
      return;
    }

    Get.bottomSheet(SelectItemVariantBottomSheetWidget(
      menuItem: menuItem,
      cartItem: cartItem,
      isCartUpdate: true,
    ));
  }

  RxBool isQuantitySelected(MenuItem menuItem) {
    return (menuCartList.firstWhereOrNull((item) => item.id == menuItem.id) !=
            null)
        .obs;
  }

  void onSearch(String value) {
    searchQuery(value);
    // Apply search immediately if empty or length >= 3, respecting the selected category
    if (value.isEmpty || (value.length >= 3 && loading.value == false)) {
      filteredMenu(
          categoryId: selectedCategoryId.value.isEmpty
              ? null
              : selectedCategoryId.value);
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
