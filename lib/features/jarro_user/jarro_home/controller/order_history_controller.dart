import 'dart:developer';
import 'dart:async';
import 'package:vfoods/core/helpers/exports.dart';
import 'package:vfoods/services/local_db_service.dart';
import 'package:vfoods/core/models/response_model/user_order/order_history_response.dart';

class OrderHistoryController extends GetxController {
  final apiService = DioClient().apiService;
  RxList<OrderHistory> orderHistory = RxList<OrderHistory>();

  final Set<String> _shownOrderStatus = {};
  bool _isDialogShowing = false;
  String? userMobile;
  String? userName;

  Future<void> getOrderHistory(
      {bool isFirstTime = false, String? restaurantId}) async {
    final syncController = Get.find<SyncController>();
    userMobile = StorageService().userMobile;
    userName = StorageService().userFullName;

    try {
      if (userMobile == null) return;

      // 1. Load from local store first
      if (restaurantId != null) {
        final localData = await LocalDatabaseService.instance.getOrderHistory(restaurantId);
        if (localData != null) {
          final res = OrderHistoryResponse.fromJson(localData);
          _handleOrderHistory(res, isFirstTime, fromLocalCache: true);
          syncController.setStatus(SyncStatus.partiallySynced);
        }
      }

      // 2. Fetch from API
      if (syncController.isOnline) {
        syncController.setStatus(SyncStatus.syncing);
        var res = await apiService.getUserOrders(
            mobile: userMobile, restaurantId: restaurantId);
        
        _handleOrderHistory(res, isFirstTime);

        // 3. Save to local store
        if (restaurantId != null) {
          await LocalDatabaseService.instance.saveOrderHistory(res.toJson(), restaurantId);
        }
        syncController.setStatus(SyncStatus.synced);
      }
    } catch (e, stackTrace) {
      log("❌ getOrderHistory error: $e");
      syncController.setStatus(SyncStatus.offline);
      ErrorHandler.handleError(e, stackTrace: stackTrace);
    }
  }

  void _handleOrderHistory(OrderHistoryResponse res, bool isFirstTime,
      {bool fromLocalCache = false}) {
    final orders = res.orders ?? [];

    if (orders.isEmpty) {
      orderHistory.clear();
      return;
    }

    orderHistory.assignAll(orders);
    final latestOrder = orderHistory.first;
    connectUserSocket();

    if (latestOrder.status == OrderStatus.delivered ||
        latestOrder.status == OrderStatus.completed) {
      _shownOrderStatus.clear();
      return;
    }

    final key =
        "${latestOrder.orderNumber}-${latestOrder.status?.stringValue}";
    final lastSavedKey = StorageService().lastShownOrder;

    bool shouldShowDialog = !_shownOrderStatus.contains(key) &&
        (latestOrder.status != OrderStatus.delivered &&
                latestOrder.status != OrderStatus.cancelled &&
                latestOrder.status != OrderStatus.completed ||
            lastSavedKey != key);

    if (shouldShowDialog && isFirstTime) {
      if (handleOrderStatusDialog(latestOrder)) {
        // Only mark as shown when coming from API (not local cache)
        // so that if local cache fires first, the API response can still show the dialog
        if (!fromLocalCache) {
          _shownOrderStatus.add(key);
        }

        if (latestOrder.status == OrderStatus.delivered ||
            latestOrder.status == OrderStatus.cancelled ||
            latestOrder.status == OrderStatus.completed) {
          StorageService().setLastShownOrder(key);
        }
      }
    }
  }

  void connectUserSocket() {
    if (userMobile != null &&
        UserSocketService.instance.isConnected.value == false) {
      UserSocketService.instance
          .ensureConnection(mobile: userMobile!, name: userName ?? '');
    }
  }

  OrderStatus? get getFirstActiveOrderStatus {
    final activeStatuses = {
      OrderStatus.pending,
      OrderStatus.preparing,
      OrderStatus.ready,
      OrderStatus.delivered,
    };
    for (final order in orderHistory) {
      if (activeStatuses.contains(order.status)) {
        return order.status;
      }
    }

    return null;
  }

  bool handleOrderStatusDialog(OrderHistory order) {
    if (_isDialogShowing) {
      Get.back();
      _isDialogShowing = false;
    }

    showOrderStatusDialog(
      title: getTitle(order.status),
      message: "Your order #${order.orderNumber} ${getMessage(order.status)}",
      icon: getIcon(order.status),
      iconColor: getColor(order.status),
    );

    _isDialogShowing = true;
    return true;
  }

  String getTitle(OrderStatus? status) {
    switch (status) {
      case OrderStatus.pending:
        return "Order Pending";
      case OrderStatus.preparing:
        return "Order Preparing";
      case OrderStatus.ready:
        return "Order Ready";
      case OrderStatus.delivered:
        return "Order Delivered";
      case OrderStatus.cancelled:
        return "Order Cancelled";
      case OrderStatus.completed:
        return "Order Completed";
      default:
        return "Order Update";
    }
  }

  String getMessage(OrderStatus? status) {
    switch (status) {
      case OrderStatus.pending:
        return "is being pending.";
      case OrderStatus.preparing:
        return "is being prepared.";
      case OrderStatus.ready:
        return "is ready for pickup.";
      case OrderStatus.delivered:
        return "has been delivered.";
      case OrderStatus.cancelled:
        return "has been cancelled.";
      case OrderStatus.completed:
        return "has been completed.";
      default:
        return "status updated.";
    }
  }

  IconData getIcon(OrderStatus? status) {
    switch (status) {
      case OrderStatus.pending:
        return Icons.pending_actions_sharp;
      case OrderStatus.preparing:
        return Icons.restaurant_menu;
      case OrderStatus.ready:
        return Icons.fastfood;
      case OrderStatus.delivered:
        return Icons.check_circle;
      case OrderStatus.cancelled:
        return Icons.cancel;
      case OrderStatus.completed:
        return Icons.check_circle_outline;
      default:
        return Icons.info;
    }
  }

  Color getColor(OrderStatus? status) {
    switch (status) {
      case OrderStatus.pending:
        return Colors.orange;
      case OrderStatus.preparing:
        return Colors.orange;
      case OrderStatus.ready:
        return AppColors.blue;
      case OrderStatus.delivered:
        return AppColors.green;
      case OrderStatus.cancelled:
        return AppColors.red;
      case OrderStatus.completed:
        return AppColors.green;
      default:
        return Colors.grey;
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
              Icon(icon, color: iconColor ?? AppColors.blue, size: 28),
            if (icon != null) horizontalSpace8,
            Expanded(child: Text(title, style: const TextStyle(fontSize: 18))),
          ],
        ),
        content: Text(message, style: f16RegularBlack),
        actions: [
          TextButton(
            onPressed: () {
              Get.back();
              _isDialogShowing = false;
              if (onButtonPressed != null) onButtonPressed();
            },
            child: Text(buttonText),
          ),
        ],
      ),
      barrierDismissible: false,
    );
  }

  bool get isAnyOrderPending {
    return orderHistory.any((order) =>
        order.status == OrderStatus.pending ||
        order.status == OrderStatus.preparing ||
        order.status == OrderStatus.ready);
  }

  int get deliveredOrdersCount {
    return orderHistory
        .where((order) => order.status == OrderStatus.delivered)
        .length;
  }

  int get totalOrdersCount {
    return orderHistory.length;
  }

  int get pendingOrdersCount {
    return orderHistory
        .where((order) =>
            order.status == OrderStatus.pending ||
            order.status == OrderStatus.preparing ||
            order.status == OrderStatus.ready)
        .length;
  }

  double get totalSubtotal {
    return orderHistory.fold(
        0.0, (sum, order) => sum + (order.charges?.subTotal ?? 0));
  }

  double get totalDiscount {
    return orderHistory.fold(
        0.0, (sum, order) => sum + (order.charges?.discount ?? 0));
  }

  double get totalGrandTotal {
    return orderHistory.fold(
        0.0, (sum, order) => sum + (order.charges?.grandTotal ?? 0));
  }

  Map<String, double> get totalCharges {
    Map<String, double> charges = {};

    for (var order in orderHistory) {
      if (order.charges?.appliedCharges != null) {
        for (var charge in order.charges!.appliedCharges!) {
          final chargeName = charge.name ?? 'Charge';
          final chargeAmount = charge.amount ?? 0;
          charges[chargeName] = (charges[chargeName] ?? 0) + chargeAmount;
        }
      }
    }

    return charges;
  }
}
