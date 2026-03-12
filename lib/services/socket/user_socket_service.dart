import 'dart:developer';

import 'package:vfoods/core/helpers/exports.dart';
// ignore: library_prefixes
import 'package:socket_io_client/socket_io_client.dart' as IO;
import 'package:vfoods/core/models/response_model/user_order/socket_user_model.dart';
import 'package:vfoods/features/jarro_user/jarro_home/controller/order_history_controller.dart';
import 'package:vfoods/features/jarro_user/user%20payment/controller/payment_controller.dart';
import 'package:vfoods/features/jarro_user/user%20payment/user_payment.dart';
import 'package:vfoods/core/models/response_model/payments/socket_payment_model.dart';
import 'package:vfoods/features/jarro_user/user%20payment/widgets/payment_status_dialog.dart';
import 'package:vfoods/features/jarro_user/jarro_home/controller/user_order_controller.dart';
import 'package:vfoods/features/notifications/controllers/notification_controller.dart';

class UserSocketService extends GetxService {
  static UserSocketService get instance => Get.find<UserSocketService>();
  late IO.Socket socket;
  RxBool isConnected = false.obs;
  Rxn<SocketUserOrderStatus> currentOrder = Rxn<SocketUserOrderStatus>();

  String? userMobile;
  String? userName;
  bool _isInitialized = false;

  /// Ensures socket connection exists. If already connected with same credentials, reuses it.
  /// If credentials changed, reconnects with new credentials.
  Future<void> ensureConnection({
    required String mobile,
    required String name,
  }) async {
    // If already initialized with same credentials and connected, do nothing
    if (_isInitialized &&
        userMobile == mobile &&
        userName == name &&
        isConnected.value) {
      log('Socket already connected with same credentials, reusing connection');
      return;
    }

    // If credentials changed, disconnect and reinitialize
    if (_isInitialized && (userMobile != mobile || userName != name)) {
      log('Credentials changed, reconnecting with new credentials');
      disconnect();
      _isInitialized = false;
    }

    // Initialize if not already initialized
    if (!_isInitialized) {
      await initialize(mobile: mobile, name: name);
      connect();
    }
  }

  Future<void> initialize(
      {required String mobile, required String name}) async {
    userMobile = mobile;
    userName = name;

    final url = '${AppConstants.baseUrl}/?mobile=$mobile&name=$name';
    socket = IO.io(
      url,
      IO.OptionBuilder()
          .setTransports(['websocket'])
          .enableReconnection()
          .build(),
    );
    log('user socket url: $url');
    socket.onConnectError((data) {
      isConnected.value = false;
      log('user socket connect error: $data');
    });
    socket.onConnect((v) {
      isConnected.value = true;
      log('user connected to socket $v');
    });
    socket.onDisconnect((_) {
      isConnected.value = false;
      log('user disconnected from socket');
    });
    socket.onAny(handleEvent);
    _isInitialized = true;
  }

  void connect() async {
    socket.connect();
  }

  void disconnect() {
    socket.disconnect();
  }

  void emit(String event, dynamic data) {
    socket.emit(event, data);
  }

  void off(String event) {
    socket.off(event);
  }

  void handleEvent(String event, dynamic data) async {
    log('user socket event: $event, data: $data, type: ${data.runtimeType}');

    switch (event) {
      case 'orderStatus':
        final order = SocketUserOrderStatus.fromJson(data);
        currentOrder.value = order; // Store current order
        log('Order status update: ${order.status}');

        OrderHistoryController orderHistoryController =
            Get.isRegistered<OrderHistoryController>()
                ? Get.find<OrderHistoryController>()
                : Get.put(OrderHistoryController());

        String? restaurantId;
        if (Get.isRegistered<UserOrderController>()) {
          restaurantId = Get.find<UserOrderController>()
              .qrInfoResponse
              .value
              ?.table
              ?.restaurant
              ?.id;
        }

        await orderHistoryController.getOrderHistory(
            isFirstTime: true, restaurantId: restaurantId);

        // Show dialog when order is cancelled
        if (order.status == OrderStatus.cancelled) {
          _showOrderCancelledDialog(
            message: order.message ?? 'Your order has been cancelled',
            amount: order.amount,
            tableNumber: order.tableNumber,
          );
        }
        // Show payment screen when order is delivered and no orders are pending
        else if (order.status == OrderStatus.delivered &&
            !orderHistoryController.isAnyOrderPending) {
          // Clear any old payment status for the new order
          final storage = GetStorage();
          storage.remove('payment_verification_status');

          Get.to(
            () => const UserPaymentScreen(),
            binding: BindingsBuilder.put(() => UserPaymentController()),
          );
        }
        break;

      case 'payment_status_updated':
        final statusUpdate = PaymentStatusUpdatedSocketModel.fromJson(data);

        // Update UserPaymentController if it's active
        if (Get.isRegistered<UserPaymentController>()) {
          final controller = Get.find<UserPaymentController>();
          controller.paymentVerificationStatus.value =
              statusUpdate.status ?? 'pending';
          // Save to storage to persist across app restarts
          final storage = GetStorage();
          storage.write(
              'payment_verification_status', statusUpdate.status ?? 'pending');
        } else {
          // Even if controller is not registered, save to storage
          final storage = GetStorage();
          storage.write(
              'payment_verification_status', statusUpdate.status ?? 'pending');
        }

        // Refresh order history to reflect changes
        OrderHistoryController orderHistoryController =
            Get.isRegistered<OrderHistoryController>()
                ? Get.find<OrderHistoryController>()
                : Get.put(OrderHistoryController());

        String? restaurantId;
        if (Get.isRegistered<UserOrderController>()) {
          restaurantId = Get.find<UserOrderController>()
              .qrInfoResponse
              .value
              ?.table
              ?.restaurant
              ?.id;
        }

        await orderHistoryController.getOrderHistory(
            isFirstTime: true, restaurantId: restaurantId);

        // If payment is verified, close payment screen first
        if (statusUpdate.status?.toLowerCase() == 'verified') {
          // Close payment screen if it's open
          if (Get.currentRoute.contains('UserPaymentScreen')) {
            Get.back();
          }

          // Wait a bit for screen to close and bottom button to shrink
          await Future.delayed(const Duration(milliseconds: 300));
        }

        // Show dialog for both verified and rejected
        PaymentStatusDialog.show(
          status: statusUpdate.status ?? 'pending',
          message: statusUpdate.message ?? "Payment status updated",
          rejectionReason: statusUpdate.rejectionReason,
        );
        break;

      case 'invoiceGenerated':
        // Clear payment status from storage as payment is complete
        final storage = GetStorage();
        storage.remove('payment_verification_status');

        // Clear controller status if it's registered
        if (Get.isRegistered<UserPaymentController>()) {
          Get.find<UserPaymentController>().paymentVerificationStatus.value =
              'verified';
        }

        // Call getUserOrders API to refresh order data
        if (Get.isRegistered<OrderHistoryController>()) {
          String? restaurantId;
          if (Get.isRegistered<UserOrderController>()) {
            restaurantId = Get.find<UserOrderController>()
                .qrInfoResponse
                .value
                ?.table
                ?.restaurant
                ?.id;
          }
          await Get.find<OrderHistoryController>()
              .getOrderHistory(isFirstTime: true, restaurantId: restaurantId);
        }

        // Close payment screen if it's open
        if (Get.currentRoute.contains('UserPaymentScreen')) {
          Get.back();
        }

        // Close any existing dialog
        if (Get.isDialogOpen ?? false) {
          Get.back();
        }

        // Wait a bit for screen to close and bottom button to shrink
        await Future.delayed(const Duration(milliseconds: 300));

        // Show payment verified dialog with invoice button
        PaymentStatusDialog.show(
          status: 'verified',
          message: data['message'] ??
              AppStrings.paymentVerifiedAndInvoiceGenerated.tr,
          invoiceId: data['invoiceId'],
        );
        break;

      case 'newNotification':
        // Refresh notification controller if it's registered
        if (Get.isRegistered<NotificationController>()) {
          final controller = Get.find<NotificationController>();
          await controller.refreshAll();
        }
        break;

      default:
        break;
    }
  }

  void _showOrderCancelledDialog({
    required String message,
    num? amount,
    String? tableNumber,
  }) {
    Get.dialog(
      barrierDismissible: false,
      PopScope(
        canPop: false,
        child: AlertDialog(
          shape:
              RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
          title: Row(
            children: [
              const Icon(Icons.cancel, color: AppColors.red, size: 28),
              horizontalSpace8,
              Expanded(
                child: Text(
                  AppStrings.orderCancelled.tr,
                  style: const TextStyle(fontSize: 18),
                ),
              ),
            ],
          ),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(message, style: f16RegularBlack),
              if (amount != null) ...[
                verticalSpace12,
                Text(
                  'Amount: ₹${amount.toStringAsFixed(2)}',
                  style: f14RegularBlack,
                ),
              ],
              if (tableNumber != null) ...[
                verticalSpace8,
                Text(
                  'Table: $tableNumber',
                  style: f14RegularBlack,
                ),
              ],
            ],
          ),
          actions: [
            ElevatedButton(
              onPressed: () {
                Get.back(); // Close dialog
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.primary,
                foregroundColor: AppColors.white,
              ),
              child: Text(AppStrings.ok.tr),
            ),
          ],
        ),
      ),
    );
  }

  void reconnectWithNewCredentials(String mobile, String name) {
    disconnect();
    _isInitialized = false;
    initialize(mobile: mobile, name: name);
    connect();
  }
}
