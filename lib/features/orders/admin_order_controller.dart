import 'dart:developer';
import 'package:vfoods/core/helpers/exports.dart';

import 'package:vfoods/core/models/response_model/admin_order/admin_order_response.dart';

class AdminOrderController extends GetxController {
  final apiService = DioClient().apiService;

  // Observables
  final RxList<AdminOrder> orders = <AdminOrder>[].obs;
  final RxBool isLoading = false.obs;
  final RxString errorMessage = "".obs;
  OrderStatus? selectedStatus;
  List<OrderStatus> statusList = OrderStatus.values.toList();
  // Pagination (अगर बाद में चाहिए तो)
  int currentPage = 1;
  final int limit = 20;

  @override
  void onReady() {
    super.onReady();
    fetchOrders();
  }

  /// Fetch Orders from API
  Future<void> fetchOrders() async {
    try {
      isLoading.value = true;
      final res = await apiService.getAdminOrders(
        status: selectedStatus?.stringValue,
        page: currentPage,
        limit: limit,
      );

      if (res.success == true) {
        orders.assignAll(res.data ?? []);
        log("✅ Admin Orders Fetched: ${orders.length}");
      } else {
        errorMessage.value = res.message ?? "Something went wrong";
        log("⚠️ API Error: ${errorMessage.value}");
      }
    } catch (e) {
      errorMessage.value = e.toString();
      log("❌ Exception fetching admin orders: $e");
    } finally {
      isLoading.value = false;
    }
  }

  /// Update order status (pending → preparing → completed)
  Future<void> updateOrderStatus(String orderId, OrderStatus newStatus) async {
    try {
      log("🔄 Updating order $orderId to $newStatus...");

      // final response = await apiService.updateOrderStatus(
      //   orderId: orderId,
      //   status: newStatus,
      // );

      // if (response.success == true) {
      //   // update locally also
      final index = orders.indexWhere((o) => o.id == orderId);
      if (index != -1) {
        orders[index].status = newStatus;
        orders.refresh();
      }
      //   log("✅ Order $orderId updated to $newStatus");
      // } else {
      //   log("⚠️ Failed to update: ${response.message}");
      // }
    } catch (e) {
      log("❌ Error updating order status: $e");
    } finally {}
  }
}
