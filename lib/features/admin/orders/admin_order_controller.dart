import 'dart:developer';
import 'package:vfoods/core/helpers/exports.dart';

import 'package:vfoods/core/models/response_model/admin_order/admin_order_response.dart';
import 'package:vfoods/core/models/response_model/admin_order/order_count_response.dart';

class AdminOrderController extends GetxController {
  final apiService = DioClient().apiService;
  final RxList<AdminOrder> orders = <AdminOrder>[].obs;
  final Rx<AdminOrder?> selectedOrder = Rx<AdminOrder?>(null);
  final RxBool isLoading = false.obs;
  final RxString errorMessage = "".obs;
  final Rx<OrderStatus?> selectedStatus = Rx<OrderStatus?>(null);
  List<OrderStatus> statusList = OrderStatus.values.toList();
  final Rx<Counts?> orderCounts = Rx<Counts?>(null);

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

  Future<void> fetchOrders() async {
    try {
      Helpers.showLoading();
      final res = await apiService.getAdminOrders(
        status: selectedStatus.value?.stringValue ??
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
      Helpers.dismissLoadingWidget();
    } catch (e) {
      log("❌ Exception fetching admin orders: $e");
    } finally {
      Helpers.dismissLoadingWidget();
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
          // Create a new order object with updated status to trigger reactive update
          final updatedOrder = orders[index];
          updatedOrder.status = newStatus;

          // Replace the order in the list to trigger GetX reactivity
          orders[index] = updatedOrder;
          orders.refresh();

          // Update selected order if it's the same one
          if (selectedOrder.value?.id == orderId) {
            selectedOrder.value = updatedOrder;
            selectedOrder.refresh(); // Force UI update
          }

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

  /// Check if invoice exists for the selected order
  Future<void> checkInvoiceExists(AdminOrder order) async {
    if (order.user == null || order.id == null) return;

    try {
      final response = await apiService.getInvoices(
        userName: order.user?.name,
        userMobile: order.user?.mobile,
        page: 1,
        limit: 10, // Get more to find the right one
      );

      // Find invoice that matches this order's ID
      if (response.data != null && response.data!.isNotEmpty) {
        final matchingInvoice = response.data!.firstWhere(
          (invoice) => invoice.parentOrderId == order.id,
          orElse: () => response.data!.first, // Fallback (shouldn't happen)
        );

        // Check if we found a matching invoice
        if (matchingInvoice.parentOrderId == order.id) {
          order.invoiceId = matchingInvoice.id;

          // Update in orders list
          final index = orders.indexWhere((o) => o.id == order.id);
          if (index != -1) {
            orders[index] = order;
            orders.refresh();
          }

          // Update selected order
          if (selectedOrder.value?.id == order.id) {
            selectedOrder.value = order;
          }

          log("✅ Invoice exists for order ${order.id}: ${matchingInvoice.id}");
        } else {
          // No matching invoice found
          order.invoiceId = null;
          log("ℹ️ No invoice found for order ${order.id}");
        }
      } else {
        // No invoice found, ensure invoiceId is null
        order.invoiceId = null;
        log("ℹ️ No invoice found for order ${order.id}");
      }
    } catch (e) {
      log("❌ Error checking invoice existence: $e");
      // On error, assume no invoice
      order.invoiceId = null;
    }
  }
}
