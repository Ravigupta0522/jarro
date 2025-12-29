import 'dart:developer';

import 'package:vfoods/core/helpers/constants.dart';
import 'package:vfoods/core/helpers/exports.dart';
// ignore: library_prefixes
import 'package:socket_io_client/socket_io_client.dart' as IO;
import 'package:vfoods/core/models/response_model/user_order/socket_user_model.dart';
import 'package:vfoods/features/jarro_user/jarro_home/controller/order_history_controller.dart';
import 'package:vfoods/features/jarro_user/payment/controller/payment_controller.dart';
import 'package:vfoods/features/jarro_user/payment/payment.dart';
import 'package:vfoods/features/jarro_user/feedback/feedback_screen.dart';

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

    if (event != 'orderStatus') return;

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

    if (order.status == OrderStatus.delivered) {
      if (orderHistoryController != null) {
        // First show payment screen
        Get.to(
          () => const PaymentScreen(),
          binding: BindingsBuilder.put(() => PaymentController()),
        )?.then((_) {
          // After payment screen is closed, show feedback dialog
          _showFeedbackDialog(order);
        });
      }
    }
  }

  void _showFeedbackDialog(SocketUserOrderStatus order) {
    log('🎯 Showing feedback dialog for order: ${order.orderId}');

    // Small delay to ensure smooth transition
    Future.delayed(const Duration(milliseconds: 500), () {
      if (Get.context != null) {
        Get.dialog(
          Dialog(
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(24),
            ),
            child: Container(
              padding: const EdgeInsets.all(24),
              decoration: BoxDecoration(
                gradient: const LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: [
                    Color(0xFF667EEA),
                    Color(0xFF764BA2),
                  ],
                ),
                borderRadius: BorderRadius.circular(24),
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  // Icon
                  Container(
                    padding: const EdgeInsets.all(16),
                    decoration: const BoxDecoration(
                      color: Colors.white,
                      shape: BoxShape.circle,
                    ),
                    child: const Icon(
                      Icons.rate_review_rounded,
                      size: 48,
                      color: Color(0xFF667EEA),
                    ),
                  ),
                  const SizedBox(height: 20),
                  // Title
                  const Text(
                    'Order Completed! 🎉',
                    style: TextStyle(
                      fontSize: 24,
                      fontWeight: FontWeight.bold,
                      color: Colors.white,
                    ),
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: 12),
                  // Message
                  Text(
                    'We hope you enjoyed your meal!\nPlease share your feedback.',
                    style: TextStyle(
                      fontSize: 15,
                      color: Colors.white.withOpacity(0.9),
                      height: 1.5,
                    ),
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: 24),
                  // Buttons
                  Row(
                    children: [
                      Expanded(
                        child: OutlinedButton(
                          onPressed: () => Get.back(),
                          style: OutlinedButton.styleFrom(
                            foregroundColor: Colors.white,
                            side:
                                const BorderSide(color: Colors.white, width: 2),
                            padding: const EdgeInsets.symmetric(vertical: 14),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(12),
                            ),
                          ),
                          child: const Text(
                            'Maybe Later',
                            style: TextStyle(
                              fontSize: 15,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: ElevatedButton(
                          onPressed: () {
                            Get.back(); // Close dialog
                            // Navigate to feedback screen
                            Get.to(
                              () => FeedbackScreen(
                                orderId: order.orderId,
                                restaurantId:
                                    null, // Will use default from controller
                              ),
                            );
                          },
                          style: ElevatedButton.styleFrom(
                            backgroundColor: Colors.white,
                            foregroundColor: const Color(0xFF667EEA),
                            padding: const EdgeInsets.symmetric(vertical: 14),
                            elevation: 0,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(12),
                            ),
                          ),
                          child: const Text(
                            'Give Feedback',
                            style: TextStyle(
                              fontSize: 15,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
          barrierDismissible: true,
        );
      }
    });
  }

  void reconnectWithNewCredentials(String mobile, String name) {
    disconnect();
    initialize(mobile: mobile, name: name);
    connect();
  }
}
