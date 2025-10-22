import 'dart:developer';

import 'package:vfoods/core/helpers/constants.dart';
import 'package:vfoods/core/helpers/exports.dart';
// ignore: library_prefixes
import 'package:socket_io_client/socket_io_client.dart' as IO;
import 'package:vfoods/core/models/response_model/user_order/socket_user_model.dart';
import 'package:vfoods/features/jarro_user/user_widgets/order_status_dialog.dart';
import 'package:vfoods/features/jarro_user/jarro_home/controller/order_history_controller.dart';
import 'package:vfoods/features/jarro_user/payment/payment.dart';

import '../../features/jarro_user/payment/controller/payment_controller.dart';

class UserSocketService extends GetxService {
  static UserSocketService get instance => Get.find<UserSocketService>();
  late IO.Socket socket;
  RxBool isConnected = false.obs;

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
          .setTransports(['websocket']) // <-- important!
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

  void handleEvent(String event, dynamic data) {
    log('user socket event: $event, data: $data type ${data.runtimeType}');
    switch (event) {
      case 'orderStatus':
        // Handle order status changes
        log('Order status update: $data');
        SocketUserOrderStatus order = SocketUserOrderStatus.fromJson(data);
        _showOrderStatusDialog(order);
        if (order.status == OrderStatus.delivered) {
          Future.delayed(const Duration(milliseconds: 300), () {
            Get.to(() => const PaymentScreen(), binding: BindingsBuilder(() {
              Get.put(PaymentController());
            }));
          });
        }
        break;
      default:
        log('Unhandled user socket event: $event');
    }
  }

  void _showOrderStatusDialog(SocketUserOrderStatus order) {
    Get.find<OrderHistoryController>().getOrderHistory();
    Get.dialog(
      OrderStatusDialog(order: order),
      barrierDismissible: true,
    );
  }

  void reconnectWithNewCredentials(String mobile, String name) {
    disconnect();
    initialize(mobile: mobile, name: name);
    connect();
  }
}
