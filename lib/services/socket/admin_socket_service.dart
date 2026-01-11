import 'dart:developer';

import 'package:vfoods/core/helpers/exports.dart';
// ignore: library_prefixes
import 'package:socket_io_client/socket_io_client.dart' as IO;
import 'package:vfoods/core/models/response_model/user_order/socket_order_model.dart';
import 'package:vfoods/features/admin/orders/controller/admin_order_controller.dart';
import 'package:vfoods/features/admin/orders/views/widgets/new_order_dialog_widget.dart';
import 'package:vfoods/features/admin/admin_payments/controller/payments_controller.dart';
import 'package:vfoods/features/admin/admin_payments/views/widgets/new_payment_dialog_widget.dart';
import 'package:vfoods/core/models/response_model/payments/socket_payment_model.dart';
import 'package:vfoods/core/models/response_model/payments/get_payment_res.dart';

class AdminSocketService extends GetxService {
  static AdminSocketService get instance => Get.find<AdminSocketService>();
  late IO.Socket socket;
  RxBool isConnected = false.obs;
  RxBool isNewOrderDialogOpen = false.obs;
  RxBool isNewPaymentDialogOpen = false.obs;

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
        // Prevent duplicate dialogs
        if (isNewPaymentDialogOpen.value) {
          log('Payment dialog already open, ignoring duplicate event');
          return;
        }

        // Refresh payment list if controller is registered
        if (Get.isRegistered<AdminPaymentsController>()) {
          Get.find<AdminPaymentsController>().selectedStatus.value = null;
          Get.find<AdminPaymentsController>()
              .getPaymentSubmissions(isRefresh: true);
        }

        NewPaymentSubmissionSocketModel socketPayment =
            NewPaymentSubmissionSocketModel.fromJson(data);

        // Set flag before showing dialog
        isNewPaymentDialogOpen.value = true;

        // Show dialog with socket data only
        Get.dialog(
          NewPaymentDialogWidget(
            payment: _createPaymentFromSocket(socketPayment),
          ),
          barrierDismissible: false,
        ).then((_) {
          // Clear flag when dialog is closed
          isNewPaymentDialogOpen.value = false;
        });
        break;

      case 'orderStatusUpdated':
        // When order status is updated on another system, refresh the list
        log('📦 Order status updated: $data');
        if (Get.isRegistered<AdminOrderController>()) {
          Get.find<AdminOrderController>().fetchOrders(showLoading: false);
          Get.find<AdminOrderController>().fetchOrderStatusCount();
        }
        break;

      case 'paymentStatusUpdated':
        // When payment is approved/rejected on another system, refresh the list
        log('💳 Payment status updated: $data');
        if (Get.isRegistered<AdminPaymentsController>()) {
          Get.find<AdminPaymentsController>()
              .getPaymentSubmissions(isRefresh: true);
        }
        break;

      default:
    }
  }

  // Helper method to create PaymentSubmission from socket data
  PaymentSubmission _createPaymentFromSocket(
      NewPaymentSubmissionSocketModel socketPayment) {
    return PaymentSubmission(
      id: socketPayment.submissionId,
      user: PaymentUser(
        name: socketPayment.userName,
        mobile: socketPayment.userMobile,
      ),
      tableId: PaymentTableId(
        id: socketPayment.tableId,
        tableNumber: socketPayment.tableName,
      ),
      amount: double.tryParse(socketPayment.amount ?? '0') ?? 0,
      screenshotUrl: socketPayment.screenshotUrl,
      comments: socketPayment.comments,
      status: 'pending_verification',
      submittedAt: DateTime.now(),
    );
  }
}
