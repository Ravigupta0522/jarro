import 'dart:developer';

import 'package:vfoods/core/helpers/constants.dart';
import 'package:vfoods/core/helpers/exports.dart';
// ignore: library_prefixes
import 'package:socket_io_client/socket_io_client.dart' as IO;
import 'package:vfoods/core/models/response_model/user_order/socket_order_model.dart';
import 'package:vfoods/features/admin/orders/admin_order_controller.dart';
import 'package:vfoods/features/admin/orders/views/widgets/new_order_dialog_widget.dart';
import 'package:vfoods/features/admin/admin_payments/controller/payments_controller.dart';
import 'package:vfoods/core/models/response_model/payments/socket_payment_model.dart';

class AdminSocketService extends GetxService {
  static AdminSocketService get instance => Get.find<AdminSocketService>();
  late IO.Socket socket;
  RxBool isConnected = false.obs;
  RxBool isNewOrderDialogOpen = false.obs;
  @override
  void onInit() {
    super.onInit();
    initialize();
  }

  Future<void> initialize() async {
    final url =
        '${AppConstants.baseUrl}/?token=${StorageService().accessToken}';
    socket = IO.io(
      url,
      IO.OptionBuilder()
          .setTransports(['websocket']) // <-- important!
          .enableReconnection()
          .build(),
    );
    log('socket url: $url');
    socket.onConnectError((data) {
      isConnected.value = false;
      log('connect error: $data');
    });
    socket.onConnect((v) {
      isConnected.value = true;
      log('connected to socket $v');
    });
    socket.onDisconnect((_) {
      isConnected.value = false;
      log('disconnected from socket');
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
    log('event: $event, data: $data type ${data.runtimeType}');
    switch (event) {
      case 'newOrder':
        Get.find<AdminOrderController>().selectedStatus.value = null;
        Get.find<AdminOrderController>().fetchOrders();
        SocketOrderModel order = SocketOrderModel.fromJson(data);

        // Set flag before showing dialog
        isNewOrderDialogOpen.value = true;

        Get.dialog(
          NewOrderDialogWidget(order: order),
          barrierDismissible: false,
        ).then((_) {
          // Clear flag when dialog is closed
          isNewOrderDialogOpen.value = false;
        });
        break;
      case 'new_payment_submission':
        final payment = NewPaymentSubmissionSocketModel.fromJson(data);
        if (Get.isRegistered<AdminPaymentsController>()) {
          Get.find<AdminPaymentsController>()
              .getPaymentSubmissions(isRefresh: true);
        }
        Helpers.showSnackBar(
          payment.message ?? "New payment submission received",
        );
        break;
      default:
    }
  }
}
