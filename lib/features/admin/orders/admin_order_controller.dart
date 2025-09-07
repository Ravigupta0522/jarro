import 'dart:developer';
import 'package:vfoods/core/helpers/exports.dart';

import 'package:vfoods/core/models/response_model/admin_order/admin_order_response.dart';
import 'package:vfoods/core/models/response_model/admin_order/get_invoice_res.dart';
import 'package:vfoods/core/models/response_model/admin_order/order_count_response.dart';

class AdminOrderController extends GetxController {
  final apiService = DioClient().apiService;
  final RxList<AdminOrder> orders = <AdminOrder>[].obs;
  final Rx<AdminOrder?> selectedOrder = Rx<AdminOrder?>(null);
  final RxBool isLoading = false.obs;
  final RxString errorMessage = "".obs;
  OrderStatus? selectedStatus;
  List<OrderStatus> statusList = OrderStatus.values.toList();
  final Rx<Counts?> orderCounts = Rx<Counts?>(null);
  Rx<GetInvoicesResponce?> invoiceResponse = Rx<GetInvoicesResponce?>(null);

  RxInt totalItem = 0.obs,
      totalPage = 0.obs,
      currentPage = 1.obs,
      limit = 20.obs;
  RxString searchQuery = "".obs;
  RxString selectedStatusFilter = "All Status".obs;
  RxString selectedDateFilter = "Today".obs;

  @override
  void onReady() {
    super.onReady();
    fetchOrders();
    fetchOrderStatusCount();
  }

  Future<void> fetchOrders({bool loading = true}) async {
    try {
      if (loading) isLoading.value = true;
      final res = await apiService.getAdminOrders(
        status: selectedStatus?.stringValue ??
            (selectedStatusFilter.value == "All Status"
                ? null
                : selectedStatusFilter.value.toLowerCase()),
        page: currentPage.value,
        limit: limit.value,
      );

      orders.assignAll(res.data ?? []);
      totalItem(res.pagination?.totalOrders ?? 0);
      currentPage(res.pagination?.page ?? 1);
      limit(res.pagination?.limit ?? 20);
      totalPage(res.pagination?.totalPages ?? 1);
    } catch (e) {
      errorMessage.value = e.toString();
      log("❌ Exception fetching admin orders: $e");
    } finally {
      isLoading.value = false;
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
          orders[index].status = newStatus;
          selectedOrder.value = orders[index];
          orders.refresh();
          selectedOrder.refresh();
          log("✅ Order status updated: $orderId to ${newStatus.stringValue}");
          await fetchOrderStatusCount();
        }
      } else {
        log("⚠️ Failed to update: ${response.message}");
      }
    } catch (e) {
      log("❌ Error updating order status: $e");
    } finally {}
  }

  Future<void> fetchOrderStatusCount() async {
    try {
      final res = await apiService.getOrdersCount();
      orderCounts.value = res.counts;
    } catch (e) {
      log("❌ Exception fetching status counts: $e");
    } finally {}
  }
}
