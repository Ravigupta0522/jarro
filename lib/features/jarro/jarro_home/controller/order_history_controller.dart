import 'dart:async';

import 'package:vfoods/core/helpers/exports.dart';
import 'package:vfoods/core/models/response_model/user_order/order_history_response.dart';

class OrderHistoryController extends GetxController {
  final apiService = DioClient().apiService;
  RxList<OrderHistory> orderHistory = RxList<OrderHistory>();
  String? userMobile;
  Timer? _timer;
  final Set<String> _shownOrderStatus = {};

  @override
  void onReady() {
    startOrderPolling();
    super.onReady();
  }

  @override
  void onClose() {
    _timer?.cancel();
    super.onClose();
  }

  void startOrderPolling() {
    // Immediately fetch once
    getOrderHistory();

    _timer = Timer.periodic(const Duration(seconds: 5), (_) {
      getOrderHistory();
    });
  }

  Future<void> getOrderHistory() async {
    userMobile = StorageService().userMobile;
    try {
      if (userMobile == null) return;
      var res = await apiService.getUserOrders(
        mobile: userMobile,
      );
      final orders = res.orders ?? [];
      if (orders.isEmpty) {
        _timer?.cancel();
        orderHistory.clear();
        return;
      }
      orderHistory.assignAll(orders);
      bool deliveredFound = false;
      for (var order in orderHistory) {
        final key = "${order.orderNumber}-${order.status?.stringValue}";

        // Skip if this status dialog was already shown
        if (_shownOrderStatus.contains(key)) continue;

        if (handleOrderStatusDialog(order)) {
          _shownOrderStatus.add(key);

          // If delivered, mark deliveredFound
          if (order.status == OrderStatus.delivered) deliveredFound = true;

          break; // Stop after showing dialog for one order
        }
      }
      if (deliveredFound ||
          orderHistory.every((o) => o.status == OrderStatus.delivered)) {
        _shownOrderStatus.clear();
      }
      if (orderHistory.every((o) => o.status == OrderStatus.delivered)) {
        _timer?.cancel();
      }
    } catch (e) {
      ErrorHandler.handleError(e);
    }
  }

  OrderStatus? get getFirstActiveOrderStatus {
    // allowed active statuses
    final activeStatuses = {
      OrderStatus.pending,
      OrderStatus.preparing,
      OrderStatus.ready,
    };

    for (final order in orderHistory) {
      if (activeStatuses.contains(order.status)) {
        return order.status; // return first matching status
      }
    }

    // if no active order found → clear list
    orderHistory.clear();
    return null;
  }

  bool handleOrderStatusDialog(OrderHistory order) {
    switch (order.status) {
      case OrderStatus.preparing:
        showOrderStatusDialog(
          title: "Order Preparing",
          message: "Your order #${order.orderNumber} is being prepared.",
          icon: Icons.restaurant_menu,
          iconColor: Colors.orange,
        );
        return true;

      case OrderStatus.ready:
        showOrderStatusDialog(
          title: "Order Ready",
          message: "Your order #${order.orderNumber} is ready for pickup.",
          icon: Icons.fastfood,
          iconColor: Colors.blue,
        );
        return true;

      case OrderStatus.delivered:
        showOrderStatusDialog(
          title: "Order Delivered",
          message: "Your order #${order.orderNumber} has been delivered.",
          icon: Icons.check_circle,
          iconColor: Colors.green,
        );
        return true;

      default:
        return false;
    }
  }

  void showOrderStatusDialog({
    required String title,
    required String message,
    IconData? icon,
    Color? iconColor,
    String buttonText = "OK",
    VoidCallback? onButtonPressed,
  }) {
    Get.dialog(
      AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: Row(
          children: [
            if (icon != null)
              Icon(icon, color: iconColor ?? Colors.blue, size: 28),
            if (icon != null) const SizedBox(width: 8),
            Expanded(child: Text(title, style: const TextStyle(fontSize: 18))),
          ],
        ),
        content: Text(message, style: const TextStyle(fontSize: 16)),
        actions: [
          TextButton(
            onPressed: () {
              Get.back();
              if (onButtonPressed != null) onButtonPressed();
            },
            child: Text(buttonText),
          ),
        ],
      ),
    );
  }
}
