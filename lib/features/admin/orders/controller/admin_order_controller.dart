import 'dart:async';
import 'dart:developer';
import 'package:excel/excel.dart';
import 'package:intl/intl.dart';
import 'package:vfoods/core/helpers/exports.dart';
import 'package:vfoods/core/helpers/file_download_helper.dart';
import 'package:vfoods/services/local_db_service.dart';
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

  final TextEditingController searchController = TextEditingController();
  final FocusNode searchFocusNode = FocusNode();
  Timer? _searchDebounce;

  List<Item> get combinedItems {
    final items = selectedOrder.value?.items ?? [];
    return _mergeDuplicateItems(items);
  }

  List<Item> _mergeDuplicateItems(List<Item> items) {
    if (items.isEmpty) return items;
    Map<String, Item> mergedMap = {};
    for (var item in items) {
      final key = '${item.name}_${item.variantLabel}_${item.priceAtOrderTime}';
      if (mergedMap.containsKey(key)) {
        final existing = mergedMap[key]!;
        final newQuantity = (existing.quantity ?? 0) + (item.quantity ?? 0);
        mergedMap[key] = Item(
          menuItemId: existing.menuItemId,
          name: existing.name,
          variantLabel: existing.variantLabel,
          quantity: newQuantity,
          priceAtOrderTime: existing.priceAtOrderTime,
        );
      } else {
        mergedMap[key] = item;
      }
    }
    return mergedMap.values.toList();
  }

  @override
  void onInit() {
    super.onInit();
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
    fetchOrders(); // Added initial fetch
  }

  void onSearch(String query) {
    searchQuery(query);
    _searchDebounce?.cancel();
    _searchDebounce = Timer(const Duration(milliseconds: 500), () {
      if (searchQuery().length > 2) {
        selectedStatusFilter.value = "All";
        selectedStatus.value = null;
        startDate.value = "";
        endDate.value = "";
        fetchOrdersBySearchOnly();
      } else if (searchQuery().isEmpty) {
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

  void onStatusSelected(String value) {
    selectedStatusFilter.value = value;
    if (value == "All") {
      selectedStatus.value = null;
    } else {
      final matchingStatus = OrderStatus.values.firstWhereOrNull(
        (status) => status.stringValue.toLowerCase() == value.toLowerCase(),
      );
      selectedStatus.value = matchingStatus;
    }
    searchFocusNode.unfocus();
    currentPage.value = 1;
    fetchOrders();
  }

  void clearDateRange() {
    startDate.value = "";
    endDate.value = "";
    currentPage.value = 1;
    fetchOrders();
  }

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

  Future<void> fetchOrders({bool showLoading = true}) async {
    final syncController = Get.find<SyncController>();
    try {
      if (showLoading) isLoading(true);
      
      final currentStatus = selectedStatus.value?.stringValue ??
            (selectedStatusFilter.value == "All"
                ? null
                : selectedStatusFilter.value.toLowerCase());

      // Load from local store first
      if (searchQuery.value.isEmpty && startDate.value.isEmpty && endDate.value.isEmpty) {
        final localData = await LocalDatabaseService.instance.getOrders(status: currentStatus);
        if (localData != null) {
          final res = AdminOrderResponse.fromJson(localData);
          _handleOrdersResponse(res);
          syncController.setStatus(SyncStatus.partiallySynced);
          // Hide main loading spinner immediately as we have data to show
          isLoading(false);
          if (!AdminSocketService.instance.isNewOrderDialogOpen.value && showLoading) {
            Helpers.dismissLoadingWidget();
          }
        }
      }

      if (syncController.isOnline) {
        syncController.setStatus(SyncStatus.syncing);
        final res = await apiService.getAdminOrders(
          status: currentStatus,
          page: currentPage.value,
          limit: limit.value,
          search: searchQuery.value.isEmpty ? null : searchQuery.value,
          startDate: startDate.value.isEmpty ? null : startDate.value,
          endDate: endDate.value.isEmpty ? null : endDate.value,
        );

        _handleOrdersResponse(res);
        if (searchQuery.value.isEmpty && startDate.value.isEmpty && endDate.value.isEmpty) {
          await LocalDatabaseService.instance.saveOrders(res.toJson(), status: currentStatus);
        }
        syncController.setStatus(SyncStatus.synced);
      }
    } catch (e) {
      log("❌ fetchOrders error: $e");
      syncController.setStatus(SyncStatus.offline);
    } finally {
      isLoading(false);
      if (!AdminSocketService.instance.isNewOrderDialogOpen.value && showLoading) {
        Helpers.dismissLoadingWidget();
      }
    }
  }

  void _handleOrdersResponse(AdminOrderResponse res) {
    orders.assignAll(res.data ?? []);
    totalItem(res.pagination?.totalOrders ?? 0);
    currentPage(res.pagination?.page ?? 1);
    limit(res.pagination?.limit ?? 20);
    totalPage(res.pagination?.totalPages ?? 1);
  }

  // Fetch orders with ONLY search query (no filters) - typically for rapid lookup, usually not cached with current scheme
  Future<void> fetchOrdersBySearchOnly() async {
    final syncController = Get.find<SyncController>();
    try {
      isLoading(true);
      syncController.setStatus(SyncStatus.syncing);
      final res = await apiService.getAdminOrders(
        status: null,
        page: currentPage.value,
        limit: limit.value,
        search: searchQuery.value.isEmpty ? null : searchQuery.value,
        startDate: null,
        endDate: null,
      );

      _handleOrdersResponse(res);
      syncController.setStatus(SyncStatus.synced);
    } catch (e) {
      log("❌ fetchOrdersBySearchOnly error: $e");
      syncController.setStatus(SyncStatus.offline);
    } finally {
      isLoading(false);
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
          await fetchOrders(showLoading: false); // Sync local store
        }
      }
    } catch (e) {
      log("❌ updateOrderStatus error: $e");
    }
  }

  Future<void> fetchOrderStatusCount() async {
    final syncController = Get.find<SyncController>();
    try {
      // Load local
      final localData = await LocalDatabaseService.instance.getOrderCounts();
      if (localData != null) {
        final res = OrderCountResponse.fromJson(localData);
        orderCounts.value = res.counts;
        syncController.setStatus(SyncStatus.partiallySynced);
      }

      if (syncController.isOnline) {
        syncController.setStatus(SyncStatus.syncing);
        final res = await apiService.getOrdersCount();
        orderCounts.value = res.counts;
        await LocalDatabaseService.instance.saveOrderCounts(res.toJson());
        syncController.setStatus(SyncStatus.synced);
      }
    } catch (e) {
      log("❌ fetchOrderStatusCount error: $e");
      syncController.setStatus(SyncStatus.offline);
    }
  }

  Future<void> fetchOrderWithCombinedItems(AdminOrder order) async {
    try {
      if (order.id == null) return;
      final res = await apiService.getOrderById(order.id!);
      if (res.success == true && res.data != null) {
        selectedOrder.value = AdminOrder(
          id: res.data!.id,
          orderNumber: res.data!.orderNumber,
          parentOrderId: res.data!.parentOrderId,
          user: res.data!.user,
          restaurantId: res.data!.restaurantId,
          tableId: res.data!.tableId,
          items: res.data!.items,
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
      }
    } catch (e) {
      log("❌ fetchOrderWithCombinedItems error: $e");
    }
  }

  Future<invoice_res.GetInvoicesResponce?> checkInvoiceExists(AdminOrder order) async {
    if (order.user == null || order.id == null) return null;
    try {
      final orderIdToCheck = order.parentOrderId ?? order.id;
      final response = await apiService.getInvoices(
        userName: order.user?.name,
        userMobile: order.user?.mobile,
        page: 1, limit: 10,
      );
      if (response.data != null && response.data!.isNotEmpty) {
        try {
          final invoice = response.data!.firstWhere((i) => i.parentOrderId == orderIdToCheck);
          order.invoiceId = invoice.id;
          selectedOrderInvoice.value = invoice_model.Invoice.fromJson(invoice.toJson());
          final index = orders.indexWhere((o) => o.id == order.id);
          if (index != -1) { orders[index] = order; orders.refresh(); }
          if (selectedOrder.value?.id == order.id) { selectedOrder.value!.invoiceId = order.invoiceId; selectedOrder.refresh(); }
          return response;
        } catch (e) {
          order.invoiceId = null; selectedOrderInvoice.value = null;
          final index = orders.indexWhere((o) => o.id == order.id);
          if (index != -1) { orders[index] = order; orders.refresh(); }
          if (selectedOrder.value?.id == order.id) { selectedOrder.value!.invoiceId = order.invoiceId; selectedOrder.refresh(); }
          return null;
        }
      } else {
        order.invoiceId = null; selectedOrderInvoice.value = null; return null;
      }
    } catch (e) { log("❌ checkInvoiceExists error: $e"); return null; }
  }

  Future<void> handleInvoiceButtonClick(AdminOrder order) async {
    try {
      Get.dialog(const Center(child: CircularProgressIndicator()), barrierDismissible: false);
      await fetchOrderWithCombinedItems(order);
      final invoiceResponse = await checkInvoiceExists(order);
      final hasInvoice = order.invoiceId?.isNotEmpty ?? false;
      final orderIdToCheck = order.parentOrderId ?? order.id;
      if (hasInvoice && invoiceResponse != null) {
        Get.back();
        if (invoiceResponse.data != null && invoiceResponse.data!.isNotEmpty) {
          try {
            final matchingInvoice = invoiceResponse.data!.firstWhere((invoice) => invoice.parentOrderId == orderIdToCheck);
            final invoice = invoice_model.Invoice.fromJson(matchingInvoice.toJson());
            selectedOrderInvoice.value = invoice;
            Get.to(() => AdminInvoicePreviewScreen(invoiceResponse: invoice_model.CreateInvoicesResponse(message: AppStrings.invoiceFetchedSuccess.tr, invoice: invoice)), binding: BindingsBuilder.put(() => AdminInvoiceController()));
          } catch (e) {
            Get.to(() => const CreateInvoiceScreen(), binding: BindingsBuilder.put(() => AdminInvoiceController()), arguments: selectedOrder.value);
          }
        } else { Helpers.showSnackBar('Invoice not found'); }
      } else {
        Get.back();
        Get.to(() => const CreateInvoiceScreen(), binding: BindingsBuilder.put(() => AdminInvoiceController()), arguments: selectedOrder.value);
      }
    } catch (e, stackTrace) { Get.back(); ErrorHandler.handleError(e, stackTrace: stackTrace); }
  }

  Future<void> exportOrdersToExcel() async {
    try {
      Helpers.showLoading();
      final res = await apiService.getAdminOrders(
        status: selectedStatus.value?.stringValue ?? (selectedStatusFilter.value == "All" ? null : selectedStatusFilter.value.toLowerCase()),
        page: 1, limit: 999999,
        search: searchQuery.value.isEmpty ? null : searchQuery.value,
        startDate: startDate.value.isEmpty ? null : startDate.value,
        endDate: endDate.value.isEmpty ? null : endDate.value,
      );
      final allOrders = res.data ?? [];
      if (allOrders.isEmpty) { Helpers.dismissLoadingWidget(); Helpers.showSnackBar('No orders to export'); return; }
      final excel = Excel.createExcel();
      final defaultSheet = excel.getDefaultSheet();
      excel.rename(defaultSheet!, 'Orders');
      final sheet = excel['Orders'];
      final headers = ['Order ID', 'Customer', 'Mobile', 'Table', 'Items', 'Total', 'Status', 'Time'];
      for (var i = 0; i < headers.length; i++) {
        final cell = sheet.cell(CellIndex.indexByColumnRow(columnIndex: i, rowIndex: 0));
        cell.value = TextCellValue(headers[i]);
        cell.cellStyle = CellStyle(bold: true, backgroundColorHex: ExcelColor.blue, fontColorHex: ExcelColor.white);
      }
      for (var i = 0; i < allOrders.length; i++) {
        final order = allOrders[i]; final rowIndex = i + 1;
        sheet.cell(CellIndex.indexByColumnRow(columnIndex: 0, rowIndex: rowIndex)).value = TextCellValue(order.orderNumber ?? 'N/A');
        sheet.cell(CellIndex.indexByColumnRow(columnIndex: 1, rowIndex: rowIndex)).value = TextCellValue(order.user?.name ?? 'Unknown');
        sheet.cell(CellIndex.indexByColumnRow(columnIndex: 2, rowIndex: rowIndex)).value = TextCellValue(order.user?.mobile ?? 'N/A');
        sheet.cell(CellIndex.indexByColumnRow(columnIndex: 3, rowIndex: rowIndex)).value = TextCellValue(order.tableId?.tableNumber ?? 'N/A');
        sheet.cell(CellIndex.indexByColumnRow(columnIndex: 4, rowIndex: rowIndex)).value = IntCellValue(order.items?.length ?? 0);
        sheet.cell(CellIndex.indexByColumnRow(columnIndex: 5, rowIndex: rowIndex)).value = DoubleCellValue(order.charges?.grandTotal ?? 0.0);
        sheet.cell(CellIndex.indexByColumnRow(columnIndex: 6, rowIndex: rowIndex)).value = TextCellValue(order.status?.stringValue.capitalizeFirstLetter() ?? 'N/A');
        sheet.cell(CellIndex.indexByColumnRow(columnIndex: 7, rowIndex: rowIndex)).value = TextCellValue(order.createdAt != null ? DateFormat('dd/MM/yyyy HH:mm').format(order.createdAt!) : 'N/A');
      }
      for (var i = 0; i < headers.length; i++) sheet.setColumnWidth(i, 20);
      final bytes = excel.encode();
      if (bytes != null) {
        final timestamp = DateFormat('yyyyMMdd_HHmmss').format(DateTime.now());
        final fileName = 'Orders_$timestamp.xlsx';
        final result = await FileDownloadHelper.downloadFile(bytes: Uint8List.fromList(bytes), fileName: fileName, mimeType: 'application/vnd.openxmlformats-officedocument.spreadsheetml.sheet');
        Helpers.dismissLoadingWidget();
        Helpers.showSnackBar(result.toLowerCase().contains('shared') ? '$result (${allOrders.length} orders)' : 'Excel file saved: $result (${allOrders.length} orders)');
      } else { Helpers.dismissLoadingWidget(); Helpers.showSnackBar('Failed to generate Excel file'); }
    } catch (e) { Helpers.dismissLoadingWidget(); Helpers.showSnackBar('Failed to export orders: $e'); }
  }

  @override
  void onClose() {
    _searchDebounce?.cancel();
    searchController.dispose();
    searchFocusNode.dispose();
    super.onClose();
  }
}
