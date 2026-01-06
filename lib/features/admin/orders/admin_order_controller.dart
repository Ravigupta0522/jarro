import 'dart:async';
import 'dart:developer';
import 'package:intl/intl.dart';
import 'package:vfoods/core/helpers/exports.dart';
import 'package:vfoods/core/models/response_model/admin_order/admin_order_response.dart';
import 'package:vfoods/core/models/response_model/admin_order/order_count_response.dart';
import 'package:vfoods/features/admin/invoice/controller/admin_invoice_controller.dart';
import 'package:vfoods/features/admin/invoice/create_invoice.dart';

class AdminOrderController extends GetxController {
  final apiService = DioClient().apiService;

  final RxList<AdminOrder> orders = <AdminOrder>[].obs;
  final Rx<AdminOrder?> selectedOrder = Rx<AdminOrder?>(null);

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
  RxString selectedStatusFilter = "All Status".obs;
  RxString startDate = "".obs;
  RxString endDate = "".obs;

  // 🔍 Search helpers
  final TextEditingController searchController = TextEditingController();
  final FocusNode searchFocusNode = FocusNode();
  Timer? _searchDebounce;

  @override
  void onReady() {
    super.onReady();
    fetchOrders();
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
        selectedStatusFilter.value = "All Status";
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
    selectedStatus.value = null;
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
    selectedStatusFilter.value = "All Status";
    selectedStatus.value = null;
    startDate.value = "";
    endDate.value = "";
    currentPage.value = 1;
  }

  void applyDateRange(DateTime start, DateTime end) {
    final formatter = DateFormat('yyyy-MM-dd');
    startDate.value = formatter.format(start);
    endDate.value = formatter.format(end);
    currentPage.value = 1;
    fetchOrders();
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
        Helpers.showLoading();
      }
      final res = await apiService.getAdminOrders(
        status: selectedStatus.value?.stringValue ??
            (selectedStatusFilter.value == "All Status"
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
      // Only dismiss loading if new order dialog is not open
      if (!AdminSocketService.instance.isNewOrderDialogOpen.value) {
        Helpers.dismissLoadingWidget();
      }
    }
  }

  // Fetch orders with ONLY search query (no filters)
  Future<void> fetchOrdersBySearchOnly() async {
    try {
      Helpers.showLoading();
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

  Future<void> checkInvoiceExists(AdminOrder order) async {
    if (order.user == null || order.id == null) return;

    try {
      final response = await apiService.getInvoices(
        userName: order.user?.name,
        userMobile: order.user?.mobile,
        page: 1,
        limit: 10,
      );

      if (response.data != null && response.data!.isNotEmpty) {
        final invoice = response.data!.firstWhere(
          (i) => i.parentOrderId == order.id,
          orElse: () => response.data!.first,
        );

        order.invoiceId = invoice.parentOrderId == order.id ? invoice.id : null;

        final index = orders.indexWhere((o) => o.id == order.id);
        if (index != -1) {
          orders[index] = order;
          orders.refresh();
        }

        if (selectedOrder.value?.id == order.id) {
          selectedOrder.value = order;
        }
      } else {
        order.invoiceId = null;
      }
    } catch (e) {
      log("❌ checkInvoiceExists error: $e");
      order.invoiceId = null;
    }
  }

  Future<void> handleInvoiceButtonClick(AdminOrder order) async {
    try {
      Get.dialog(
        const Center(child: CircularProgressIndicator()),
        barrierDismissible: false,
      );

      final response = await apiService.getOrderById(order.id ?? '');
      Get.back();

      if (response.data != null) {
        Get.to(
          () => CreateInvoiceScreen(),
          binding: BindingsBuilder.put(() => AdminInvoiceController()),
          arguments: response.data,
        );
      } else {
        Helpers.showSnackBar('Order not found');
      }
    } catch (e, stackTrace) {
      Get.back();
      ErrorHandler.handleError(e, stackTrace: stackTrace);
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
