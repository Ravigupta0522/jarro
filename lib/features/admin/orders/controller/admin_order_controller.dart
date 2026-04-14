import 'dart:async';
import 'dart:developer';
import 'package:excel/excel.dart';
import 'package:intl/intl.dart';
import 'package:vfoods/core/helpers/exports.dart';
import 'package:vfoods/core/helpers/file_download_helper.dart';
import 'package:vfoods/core/models/response_model/admin_order/admin_order_response.dart';
import 'package:vfoods/core/models/response_model/admin_order/order_count_response.dart';
import 'package:vfoods/core/models/response_model/admin_order/create_invoice_response.dart'
    as invoice_model;
import 'package:vfoods/core/models/response_model/admin_order/get_invoice_res.dart'
    as invoice_res;
import 'package:vfoods/features/admin/invoice/controller/admin_invoice_controller.dart';
import 'package:vfoods/features/admin/invoice/views/create_invoice.dart';
import 'package:vfoods/features/admin/invoice/views/invoice_preview_screen.dart';

class AdminOrderController extends GetxController {
  final apiService = DioClient().apiService;

  final RxList<AdminOrder> orders = <AdminOrder>[].obs;
  final Rx<AdminOrder?> selectedOrder = Rx<AdminOrder?>(null);
  final Rx<invoice_model.Invoice?> selectedOrderInvoice =
      Rx<invoice_model.Invoice?>(null);

  final RxBool isLoading = false.obs;
  final RxString errorMessage = "".obs;

  final Rx<OrderStatus?> selectedStatus = Rx<OrderStatus?>(null);
  final List<OrderStatus> statusList = OrderStatus.values
      .where((status) => status != OrderStatus.completed)
      .toList();
  final Rx<Counts?> orderCounts = Rx<Counts?>(null);

  RxInt totalItem = 0.obs,
      totalPage = 0.obs,
      currentPage = 1.obs,
      limit = 20.obs;

  RxString searchQuery = "".obs;
  RxString selectedStatusFilter = "All".obs;
  RxString startDate = "".obs;
  RxString endDate = "".obs;

  // 🔍 Search helpers
  final TextEditingController searchController = TextEditingController();
  final FocusNode searchFocusNode = FocusNode();
  Timer? _searchDebounce;

  // Getter to get items - backend already returns combined items from parent order
  List<Item> get combinedItems {
    final items = selectedOrder.value?.items ?? [];

    return _mergeDuplicateItems(items);
  }

  // Helper function to merge duplicate items (same name, variant, price)
  List<Item> _mergeDuplicateItems(List<Item> items) {
    if (items.isEmpty) return items;

    Map<String, Item> mergedMap = {};

    for (var item in items) {
      // Create unique key based on name, variant, and price
      final key = '${item.name}_${item.variantLabel}_${item.priceAtOrderTime}';

      if (mergedMap.containsKey(key)) {
        // Item already exists, add quantities
        final existing = mergedMap[key]!;
        final newQuantity = (existing.quantity ?? 0) + (item.quantity ?? 0);

        // Create updated item with combined quantity
        mergedMap[key] = Item(
          menuItemId: existing.menuItemId,
          name: existing.name,
          variantLabel: existing.variantLabel,
          quantity: newQuantity,
          priceAtOrderTime: existing.priceAtOrderTime,
        );
      } else {
        // New item, add to map
        mergedMap[key] = item;
      }
    }

    final mergedList = mergedMap.values.toList();

    return mergedList;
  }

  @override
  void onInit() {
    super.onInit();
    // Sync selectedStatus change to filter text (for Dashboard tap)
    ever(selectedStatus, (OrderStatus? status) {
      if (status != null) {
        selectedStatusFilter.value = status.stringValue.capitalizeFirstLetter();
      }
    });
  }

  @override
  void onReady() {
    super.onReady();
    fetchOrderStatusCount();
  }

  void onSearch(String query) {
    searchQuery(query);

    // Cancel previous debounce timer
    _searchDebounce?.cancel();

    // Add debouncing to prevent rapid API calls and keyboard event issues
    _searchDebounce = Timer(const Duration(milliseconds: 500), () {
      if (searchQuery().length > 2) {
        // Reset all filters when searching
        selectedStatusFilter.value = "All";
        selectedStatus.value = null;
        startDate.value = "";
        endDate.value = "";

        // When searching, only send search query without filters
        fetchOrdersBySearchOnly();
      } else if (searchQuery().isEmpty) {
        // When search is cleared, fetch with all filters
        fetchOrders();
      }
    });
  }

  void clearSearch() {
    _searchDebounce?.cancel();
    searchController.clear();
    searchQuery.value = "";
    currentPage.value = 1;
    fetchOrders();
  }

  // ================= STATUS FILTER =================

  void onStatusSelected(String value) {
    selectedStatusFilter.value = value;
    // Clear selectedStatus when "All" is selected or when manually changing filter
    if (value == "All") {
      selectedStatus.value = null;
    } else {
      // Update selectedStatus to match the filter selection
      // This ensures proper synchronization
      final matchingStatus = OrderStatus.values.firstWhereOrNull(
        (status) => status.stringValue.toLowerCase() == value.toLowerCase(),
      );
      selectedStatus.value = matchingStatus;
    }
    searchFocusNode.unfocus();
    currentPage.value = 1;
    fetchOrders();
  }

  // ================= DATE RANGE =================

  void clearDateRange() {
    startDate.value = "";
    endDate.value = "";
    currentPage.value = 1;
    fetchOrders();
  }

  // Clear all filters when navigating away from orders screen
  void clearAllFilters() {
    _searchDebounce?.cancel();
    searchController.clear();
    searchQuery.value = "";
    selectedStatusFilter.value = "All";
    selectedStatus.value = null;
    startDate.value = "";
    endDate.value = "";
    currentPage.value = 1;
  }

  void applyDateRange(DateTime start, DateTime end) {
    final formatter = DateFormat('yyyy-MM-dd');
    startDate.value = '${formatter.format(start)}T00:00:00';
    endDate.value = '${formatter.format(end)}T23:59:59';
    currentPage.value = 1;
    fetchOrders();
  }

  void applyToday() {
    final today = DateTime.now();
    applyDateRange(today, today);
  }

  String formatDisplayDate(String isoDate) {
    try {
      return DateFormat('dd/MM').format(DateTime.parse(isoDate));
    } catch (_) {
      return isoDate;
    }
  }

  // ================= API =================

  Future<void> fetchOrders({bool showLoading = true}) async {
    try {
      if (showLoading) {
        isLoading(true);
      }
      final res = await apiService.getAdminOrders(
        status: selectedStatus.value?.stringValue ??
            (selectedStatusFilter.value == "All"
                ? null
                : selectedStatusFilter.value.toLowerCase()),
        page: currentPage.value,
        limit: limit.value,
        search: searchQuery.value.isEmpty ? null : searchQuery.value,
        startDate: startDate.value.isEmpty ? null : startDate.value,
        endDate: endDate.value.isEmpty ? null : endDate.value,
      );

      orders.assignAll(res.data ?? []);
      totalItem(res.pagination?.totalOrders ?? 0);
      currentPage(res.pagination?.page ?? 1);
      limit(res.pagination?.limit ?? 20);
      totalPage(res.pagination?.totalPages ?? 1);
    } catch (e) {
      log("❌ fetchOrders error: $e");
    } finally {
      isLoading(false);
      // Only dismiss loading if new order dialog is not open
      if (!AdminSocketService.instance.isNewOrderDialogOpen.value &&
          showLoading) {
        Helpers.dismissLoadingWidget();
      }
    }
  }

  // Fetch orders with ONLY search query (no filters)
  Future<void> fetchOrdersBySearchOnly() async {
    try {
      isLoading(true);
      final res = await apiService.getAdminOrders(
        status: null, // No status filter
        page: currentPage.value,
        limit: limit.value,
        search: searchQuery.value.isEmpty ? null : searchQuery.value,
        startDate: null, // No date filter
        endDate: null, // No date filter
      );

      orders.assignAll(res.data ?? []);
      totalItem(res.pagination?.totalOrders ?? 0);
      currentPage(res.pagination?.page ?? 1);
      limit(res.pagination?.limit ?? 20);
      totalPage(res.pagination?.totalPages ?? 1);
    } catch (e) {
      log("❌ fetchOrdersBySearchOnly error: $e");
    } finally {
      isLoading(false);
      // Only dismiss loading if new order dialog is not open
      if (!AdminSocketService.instance.isNewOrderDialogOpen.value) {
        Helpers.dismissLoadingWidget();
      }
    }
  }

  Future<void> updateOrderStatus(String orderId, OrderStatus newStatus) async {
    try {
      final response = await apiService.updateOrderStatus(
        orderId,
        {"status": newStatus.stringValue},
      );

      if (response.success == true) {
        final index = orders.indexWhere((o) => o.id == orderId);
        if (index != -1) {
          final updatedOrder = orders[index];
          updatedOrder.status = newStatus;
          orders[index] = updatedOrder;
          orders.refresh();

          if (selectedOrder.value?.id == orderId) {
            selectedOrder.value = updatedOrder;
            selectedOrder.refresh();
          }
          await fetchOrderStatusCount();
        }
      }
    } catch (e) {
      log("❌ updateOrderStatus error: $e");
    }
  }

  Future<void> fetchOrderStatusCount() async {
    try {
      final res = await apiService.getOrdersCount();
      orderCounts.value = res.counts;
    } catch (e) {
      log("❌ fetchOrderStatusCount error: $e");
    }
  }

  // Fetch order by ID - backend returns parent order with all combined items
  Future<void> fetchOrderWithCombinedItems(AdminOrder order) async {
    try {
      if (order.id == null) {
        log("⚠️ No order ID found");
        return;
      }

      log("🔍 Fetching order with combined items for orderId: ${order.id}");

      // Call getOrderById - backend returns parent order with all sub-order items combined
      final res = await apiService.getOrderById(order.id!);

      if (res.success == true && res.data != null) {
        // Create a new AdminOrder instance to ensure proper reactivity
        final updatedOrder = AdminOrder(
          id: res.data!.id,
          orderNumber: res.data!.orderNumber,
          parentOrderId: res.data!.parentOrderId,
          user: res.data!.user,
          restaurantId: res.data!.restaurantId,
          tableId: res.data!.tableId,
          items: res.data!.items, // This will have all combined items
          specialInstructions: res.data!.specialInstructions,
          charges: res.data!.charges,
          payment: res.data!.payment,
          status: res.data!.status,
          timeStamp: res.data!.timeStamp,
          invoiceId: res.data!.invoiceId,
          createdAt: res.data!.createdAt,
          updatedAt: res.data!.updatedAt,
          v: res.data!.v,
        );

        // Update the selected order with new instance
        selectedOrder.value = updatedOrder;
      } else {
        log("⚠️ Failed to fetch order details - using current order");
        // Keep the current order if API fails
      }
    } catch (e, stackTrace) {
      log("❌ fetchOrderWithCombinedItems error: $e");
      log("Stack trace: $stackTrace");
      // Keep the current order if error occurs
    }
  }

  Future<invoice_res.GetInvoicesResponce?> checkInvoiceExists(
      AdminOrder order) async {
    if (order.user == null || order.id == null) return null;

    try {
      // If order has a parent order ID, check invoice for parent order
      final orderIdToCheck = order.parentOrderId ?? order.id;

      final response = await apiService.getInvoices(
        userName: order.user?.name,
        userMobile: order.user?.mobile,
        page: 1,
        limit: 10,
      );

      if (response.data != null && response.data!.isNotEmpty) {
        log('   Found ${response.data!.length} invoices for this user');

        // Try to find an invoice that matches this specific order
        try {
          final invoice = response.data!.firstWhere(
            (i) {
              log('   Checking invoice: ${i.id} with parentOrderId: ${i.parentOrderId}');
              return i.parentOrderId == orderIdToCheck;
            },
          );

          // Found a matching invoice
          log('   ✅ Found matching invoice: ${invoice.id}');
          order.invoiceId = invoice.id;

          // Store the full invoice object for UI use
          selectedOrderInvoice.value =
              invoice_model.Invoice.fromJson(invoice.toJson());

          final index = orders.indexWhere((o) => o.id == order.id);
          if (index != -1) {
            orders[index] = order;
            orders.refresh();
          }

          if (selectedOrder.value?.id == order.id) {
            selectedOrder.value!.invoiceId = order.invoiceId;
            selectedOrder.refresh();
          }

          // Return the response for reuse
          return response;
        } catch (e) {
          // No matching invoice found for this specific order
          log('   ℹ️ Invoice not created yet for order: $orderIdToCheck');
          order.invoiceId = null;
          selectedOrderInvoice.value = null;

          final index = orders.indexWhere((o) => o.id == order.id);
          if (index != -1) {
            orders[index] = order;
            orders.refresh();
          }

          if (selectedOrder.value?.id == order.id) {
            selectedOrder.value!.invoiceId = order.invoiceId;
            selectedOrder.refresh();
          }

          return null;
        }
      } else {
        log('   ❌ No invoices found for this user');
        order.invoiceId = null;
        selectedOrderInvoice.value = null;
        return null;
      }
    } catch (e) {
      log("❌ checkInvoiceExists error: $e");
      order.invoiceId = null;
      selectedOrderInvoice.value = null;
      return null;
    }
  }

  Future<void> handleInvoiceButtonClick(AdminOrder order) async {
    try {
      // Show loading
      Get.dialog(
        const Center(child: CircularProgressIndicator()),
        barrierDismissible: false,
      );

      // Fetch combined items from parent order first
      await fetchOrderWithCombinedItems(order);

      // Check if invoice exists and get the response
      final invoiceResponse = await checkInvoiceExists(order);

      final hasInvoice = order.invoiceId?.isNotEmpty ?? false;

      // Use parent order ID if it exists, otherwise use current order ID
      final orderIdToCheck = order.parentOrderId ?? order.id;

      if (hasInvoice && invoiceResponse != null) {
        // Invoice exists - use the response we already have
        Get.back(); // Close loading

        if (invoiceResponse.data != null && invoiceResponse.data!.isNotEmpty) {
          try {
            // Try to find exact matching invoice
            final matchingInvoice = invoiceResponse.data!.firstWhere(
              (invoice) => invoice.parentOrderId == orderIdToCheck,
            );

            // Convert to Invoice type
            final invoice =
                invoice_model.Invoice.fromJson(matchingInvoice.toJson());

            // Update controller state
            selectedOrderInvoice.value = invoice;

            final invoiceResponseData = invoice_model.CreateInvoicesResponse(
              message: AppStrings.invoiceFetchedSuccess.tr,
              invoice: invoice,
            );

            // Navigate to preview screen
            Get.to(
              () => AdminInvoicePreviewScreen(
                invoiceResponse: invoiceResponseData,
              ),
              binding: BindingsBuilder.put(() => AdminInvoiceController()),
            );
          } catch (e) {
            // No exact match found - navigate to create screen with combined items
            Get.to(
              () => const CreateInvoiceScreen(),
              binding: BindingsBuilder.put(() => AdminInvoiceController()),
              arguments: selectedOrder
                  .value, // Use selectedOrder which has combined items
            );
          }
        } else {
          Helpers.showSnackBar('Invoice not found');
        }
      } else {
        // Invoice doesn't exist - navigate to create screen with combined items
        Get.back(); // Close loading

        Get.to(
          () => const CreateInvoiceScreen(),
          binding: BindingsBuilder.put(() => AdminInvoiceController()),
          arguments:
              selectedOrder.value, // Use selectedOrder which has combined items
        );
      }
    } catch (e, stackTrace) {
      Get.back(); // Close loading if still open
      ErrorHandler.handleError(e, stackTrace: stackTrace);
    }
  }

  // Export filtered orders to Excel
  Future<void> exportOrdersToExcel() async {
    try {
      Helpers.showLoading();

      // Fetch ALL orders matching current filters (without pagination limit)
      log('🔍 Fetching all filtered orders for export...');
      final res = await apiService.getAdminOrders(
        status: selectedStatus.value?.stringValue ??
            (selectedStatusFilter.value == "All"
                ? null
                : selectedStatusFilter.value.toLowerCase()),
        page: 1,
        limit: 999999, // Large limit to get all orders
        search: searchQuery.value.isEmpty ? null : searchQuery.value,
        startDate: startDate.value.isEmpty ? null : startDate.value,
        endDate: endDate.value.isEmpty ? null : endDate.value,
      );

      final allOrders = res.data ?? [];

      if (allOrders.isEmpty) {
        Helpers.dismissLoadingWidget();
        Helpers.showSnackBar('No orders to export');
        return;
      }

      log('📊 Exporting ${allOrders.length} orders...');

      // Create Excel workbook
      final excel = Excel.createExcel();
      final defaultSheet = excel.getDefaultSheet();
      excel.rename(defaultSheet!, 'Orders');
      final sheet = excel['Orders'];

      // Add headers with styling
      final headers = [
        'Order ID',
        'Customer',
        'Mobile',
        'Table',
        'Items',
        'Total',
        'Status',
        'Time',
      ];

      for (var i = 0; i < headers.length; i++) {
        final cell =
            sheet.cell(CellIndex.indexByColumnRow(columnIndex: i, rowIndex: 0));
        cell.value = TextCellValue(headers[i]);
        cell.cellStyle = CellStyle(
          bold: true,
          backgroundColorHex: ExcelColor.blue,
          fontColorHex: ExcelColor.white,
        );
      }

      // Add data rows for ALL filtered orders
      for (var i = 0; i < allOrders.length; i++) {
        final order = allOrders[i];
        final rowIndex = i + 1;

        // Order ID
        sheet
            .cell(
                CellIndex.indexByColumnRow(columnIndex: 0, rowIndex: rowIndex))
            .value = TextCellValue(order.orderNumber ?? 'N/A');

        // Customer Name
        sheet
            .cell(
                CellIndex.indexByColumnRow(columnIndex: 1, rowIndex: rowIndex))
            .value = TextCellValue(order.user?.name ?? 'Unknown');

        // Mobile
        sheet
            .cell(
                CellIndex.indexByColumnRow(columnIndex: 2, rowIndex: rowIndex))
            .value = TextCellValue(order.user?.mobile ?? 'N/A');

        // Table
        sheet
            .cell(
                CellIndex.indexByColumnRow(columnIndex: 3, rowIndex: rowIndex))
            .value = TextCellValue(order.tableId?.tableNumber ?? 'N/A');

        // Items count
        final itemCount = order.items?.length ?? 0;
        sheet
            .cell(
                CellIndex.indexByColumnRow(columnIndex: 4, rowIndex: rowIndex))
            .value = IntCellValue(itemCount);

        // Total
        final total = order.charges?.grandTotal ?? 0.0;
        sheet
            .cell(
                CellIndex.indexByColumnRow(columnIndex: 5, rowIndex: rowIndex))
            .value = DoubleCellValue(total);

        // Status
        sheet
                .cell(CellIndex.indexByColumnRow(
                    columnIndex: 6, rowIndex: rowIndex))
                .value =
            TextCellValue(
                order.status?.stringValue.capitalizeFirstLetter() ?? 'N/A');

        // Time
        final time = order.createdAt != null
            ? DateFormat('dd/MM/yyyy HH:mm').format(order.createdAt!)
            : 'N/A';
        sheet
            .cell(
                CellIndex.indexByColumnRow(columnIndex: 7, rowIndex: rowIndex))
            .value = TextCellValue(time);
      }

      // Auto-fit columns
      for (var i = 0; i < headers.length; i++) {
        sheet.setColumnWidth(i, 20);
      }

      // Save file
      final bytes = excel.encode();
      if (bytes != null) {
        final timestamp = DateFormat('yyyyMMdd_HHmmss').format(DateTime.now());
        final fileName = 'Orders_$timestamp.xlsx';

        // Use the helper to download file (works on both web and mobile)
        final result = await FileDownloadHelper.downloadFile(
          bytes: Uint8List.fromList(bytes),
          fileName: fileName,
          mimeType:
              'application/vnd.openxmlformats-officedocument.spreadsheetml.sheet',
        );

        Helpers.dismissLoadingWidget();

        String message;
        if (result.toLowerCase().contains('shared')) {
          message = '$result (${allOrders.length} orders)';
        } else {
          message = 'Excel file saved: $result (${allOrders.length} orders)';
        }

        Helpers.showSnackBar(message);
        log('✅ Excel file action: $result with ${allOrders.length} orders');
      } else {
        Helpers.dismissLoadingWidget();
        Helpers.showSnackBar('Failed to generate Excel file');
      }
    } catch (e, stackTrace) {
      Helpers.dismissLoadingWidget();
      log('❌ exportOrdersToExcel error: $e');
      log('Stack trace: $stackTrace');
      Helpers.showSnackBar('Failed to export orders: $e');
    }
  }

  @override
  void onClose() {
    _searchDebounce?.cancel();
    searchController.dispose();
    searchFocusNode.dispose();
    super.onClose();
  }
}
