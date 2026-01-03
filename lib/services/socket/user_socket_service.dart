import 'dart:developer';

import 'package:vfoods/core/helpers/constants.dart';
import 'package:vfoods/core/helpers/exports.dart';
// ignore: library_prefixes
import 'package:socket_io_client/socket_io_client.dart' as IO;
import 'package:vfoods/core/models/response_model/user_order/socket_user_model.dart';
import 'package:vfoods/features/jarro_user/jarro_home/controller/order_history_controller.dart';
import 'package:vfoods/features/jarro_user/user%20payment/controller/payment_controller.dart';
import 'package:vfoods/features/jarro_user/user%20payment/user_payment.dart';
import 'package:vfoods/core/models/response_model/payments/socket_payment_model.dart';
import 'package:vfoods/features/jarro_user/user%20payment/widgets/payment_status_dialog.dart';

class UserSocketService extends GetxService {
  static UserSocketService get instance => Get.find<UserSocketService>();
  late IO.Socket socket;
  RxBool isConnected = false.obs;
  Rxn<SocketUserOrderStatus> currentOrder = Rxn<SocketUserOrderStatus>();

  String? userMobile;
  String? userName;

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

        // Update OrderHistoryController to refresh button
        OrderHistoryController? orderHistoryController;
        try {
          if (Get.isRegistered<OrderHistoryController>()) {
            orderHistoryController = Get.find<OrderHistoryController>();
            await orderHistoryController.getOrderHistory(isFirstTime: true);
          }
        } catch (e) {
          log('Error updating order history: $e');
        }

        // Show payment screen when order is delivered
        if (order.status == OrderStatus.delivered) {
          if (orderHistoryController != null) {
            Get.to(
              () => const UserPaymentScreen(),
              binding: BindingsBuilder.put(() => UserPaymentController()),
            );
          }
        }
        break;

      case 'payment_status_updated':
        final statusUpdate = PaymentStatusUpdatedSocketModel.fromJson(data);

        // Update UserPaymentController if it's active
        if (Get.isRegistered<UserPaymentController>()) {
          Get.find<UserPaymentController>().paymentVerificationStatus.value =
              statusUpdate.status ?? 'pending';
        }

        // Show verification dialog
        PaymentStatusDialog.show(
          status: statusUpdate.status ?? 'pending',
          message: statusUpdate.message ?? "Payment status updated",
          rejectionReason: statusUpdate.rejectionReason,
        );

        // Refresh order history to reflect changes (like order completion)
        if (Get.isRegistered<OrderHistoryController>()) {
          Get.find<OrderHistoryController>().getOrderHistory(isFirstTime: true);
        }
        break;

      default:
        break;
    }
  }

  void reconnectWithNewCredentials(String mobile, String name) {
    disconnect();
    initialize(mobile: mobile, name: name);
    connect();
  }
}
