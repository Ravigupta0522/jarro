import 'dart:collection';
import 'dart:developer';

import 'package:vfoods/core/helpers/exports.dart';
// ignore: library_prefixes
import 'package:socket_io_client/socket_io_client.dart' as IO;
import 'package:vfoods/core/models/response_model/user_order/socket_order_model.dart';
import 'package:vfoods/core/services/tts_notification_service.dart';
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

  // FIFO Queues for handling multiple simultaneous orders/payments
  final Queue<SocketOrderModel> _orderQueue = Queue<SocketOrderModel>();
  final Queue<NewPaymentSubmissionSocketModel> _paymentQueue =
      Queue<NewPaymentSubmissionSocketModel>();

  // Processing flags to prevent concurrent processing
  bool _isProcessingOrder = false;
  bool _isProcessingPayment = false;

  // Track recently processed orders to prevent duplicate dialogs
  final Set<String> _recentlyProcessedOrders = {};
  final Map<String, DateTime> _orderProcessTimestamps = {};

  // Track if socket has been initialized to prevent duplicate listeners
  bool _isInitialized = false;

  @override
  void onInit() {
    super.onInit();
    initialize();
  }

  Future<void> initialize() async {
    // 🚫 Prevent multiple initializations
    if (_isInitialized) {
      log('⏭️ Socket already initialized, skipping...');
      if (!socket.connected) {
        log('🔄 Reconnecting existing socket...');
        socket.connect();
      }
      return;
    }

    log('🚀 Initializing socket for the first time...');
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

    // Mark as initialized
    _isInitialized = true;
    log('✅ Socket initialization complete');
  }

  void connect() async {
    socket.connect();
  }

  void disconnect() {
    socket.disconnect();
    _isInitialized = false; // Reset flag for fresh initialization on next login
    log('🔌 Socket disconnected and reset for fresh initialization');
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
        try {
          SocketOrderModel order = SocketOrderModel.fromJson(data);

          // 🚫 Check if this order was recently processed (within last 5 seconds)
          final orderId = order.orderId ?? '';
          if (_recentlyProcessedOrders.contains(orderId)) {
            log('⏭️ Skipping duplicate order dialog for $orderId (recently processed)');
            return;
          }

          // 🧹 Clean up old processed orders (older than 5 seconds)
          final now = DateTime.now();
          _orderProcessTimestamps.removeWhere((id, timestamp) {
            final shouldRemove = now.difference(timestamp).inSeconds > 5;
            if (shouldRemove) {
              _recentlyProcessedOrders.remove(id);
              log('🧹 Cleaned up old processed order: $id');
            }
            return shouldRemove;
          });

          // Add order to FIFO queue
          _orderQueue.add(order);
          log('📦 Order added to queue. Queue size: ${_orderQueue.length}');

          // 🔊 Announce new order IMMEDIATELY (independent of dialog)
          // This ensures sound plays even if previous dialog is still open
          try {
            if (Get.isRegistered<TtsNotificationService>() &&
                StorageService().isTtsSoundEnabled) {
              Get.find<TtsNotificationService>().announceNewOrder(
                tableNumber: order.tableNumber ?? order.tableId,
              );
              log('🔊 TTS announcement triggered for table ${order.tableNumber ?? order.tableId}');
            } else if (!StorageService().isTtsSoundEnabled) {
              log('🔇 TTS announcement skipped - sound disabled in settings');
            }
          } catch (e) {
            log('⚠️ TTS announcement failed: $e');
          }

          // Process the queue (dialogs will show in FIFO order)
          _processOrderQueue();
        } catch (e, stackTrace) {
          log('❌ Error handling newOrder event: $e');
          log('Stack trace: $stackTrace');
        }
        break;

      case 'new_payment_submission':
        try {
          // Refresh payment list if controller is registered
          if (Get.isRegistered<AdminPaymentsController>()) {
            Get.find<AdminPaymentsController>().selectedStatus.value = null;
            Get.find<AdminPaymentsController>()
                .getPaymentSubmissions(isRefresh: true);
          }

          NewPaymentSubmissionSocketModel socketPayment =
              NewPaymentSubmissionSocketModel.fromJson(data);

          // Add payment to FIFO queue
          _paymentQueue.add(socketPayment);
          log('💳 Payment added to queue. Queue size: ${_paymentQueue.length}');

          // 🔊 Announce new payment IMMEDIATELY (independent of dialog)
          // This ensures sound plays even if previous dialog is still open
          try {
            if (Get.isRegistered<TtsNotificationService>() &&
                StorageService().isTtsSoundEnabled) {
              Get.find<TtsNotificationService>().announceNewPayment(
                tableNumber: socketPayment.tableName,
              );
              log('🔊 TTS announcement triggered for table ${socketPayment.tableName}');
            } else if (!StorageService().isTtsSoundEnabled) {
              log('🔇 TTS announcement skipped - sound disabled in settings');
            }
          } catch (e) {
            log('⚠️ TTS announcement failed: $e');
          }

          // Process the queue (dialogs will show in FIFO order)
          _processPaymentQueue();
        } catch (e, stackTrace) {
          log('❌ Error handling new_payment_submission event: $e');
          log('Stack trace: $stackTrace');
        }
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

  /// Process order queue using FIFO (First In First Out) algorithm
  /// Ensures orders are shown one at a time in the order they were received
  Future<void> _processOrderQueue() async {
    // If already processing or queue is empty, return
    if (_isProcessingOrder || _orderQueue.isEmpty) {
      log('⏸️ Queue processing skipped. Processing: $_isProcessingOrder, Queue empty: ${_orderQueue.isEmpty}');
      return;
    }

    // Set processing flag
    _isProcessingOrder = true;

    // Get the first order from queue (FIFO)
    final order = _orderQueue.removeFirst();
    log('📦 Processing order from queue. Remaining: ${_orderQueue.length}');

    // Set dialog flag
    isNewOrderDialogOpen.value = true;

    try {
      // Show dialog with transparent barrier so background UI is visible
      await Get.dialog(
        NewOrderDialogWidget(order: order),
        barrierDismissible: false,
        barrierColor:
            Colors.black.withOpacity(0.5), // Semi-transparent instead of black
      );
    } catch (e, stackTrace) {
      log('❌ Error showing order dialog: $e');
      log('Stack trace: $stackTrace');
    } finally {
      // 📝 Mark this order as recently processed to prevent duplicates
      final orderId = order.orderId ?? '';
      if (orderId.isNotEmpty) {
        _recentlyProcessedOrders.add(orderId);
        _orderProcessTimestamps[orderId] = DateTime.now();
        log('✅ Marked order $orderId as recently processed');
      }

      // Clear dialog flag
      isNewOrderDialogOpen.value = false;

      // Clear processing flag
      _isProcessingOrder = false;

      // Refresh orders to get complete data from backend
      try {
        if (Get.isRegistered<AdminOrderController>()) {
          Get.find<AdminOrderController>().fetchOrders(showLoading: false);
        }
      } catch (e) {
        log('⚠️ Could not refresh orders: $e');
      }

      // Small delay before processing next to prevent UI issues
      await Future.delayed(const Duration(milliseconds: 100));

      // Process next order in queue if any
      if (_orderQueue.isNotEmpty) {
        log('📦 Processing next order in queue...');
        _processOrderQueue();
      } else {
        log('✅ All orders processed. Queue is empty.');
      }
    }
  }

  Future<void> _processPaymentQueue() async {
    // If already processing or queue is empty, return
    if (_isProcessingPayment || _paymentQueue.isEmpty) {
      log('⏸️ Payment queue processing skipped. Processing: $_isProcessingPayment, Queue empty: ${_paymentQueue.isEmpty}');
      return;
    }

    // Set processing flag
    _isProcessingPayment = true;

    // Get the first payment from queue (FIFO)
    final socketPayment = _paymentQueue.removeFirst();
    log('💳 Processing payment from queue. Remaining: ${_paymentQueue.length}');

    // Set dialog flag
    isNewPaymentDialogOpen.value = true;

    try {
      // Show dialog with transparent barrier so background UI is visible
      await Get.dialog(
        NewPaymentDialogWidget(
          payment: _createPaymentFromSocket(socketPayment),
        ),
        barrierDismissible: false,
        barrierColor:
            Colors.black.withOpacity(0.5), // Semi-transparent instead of black
      );
    } catch (e, stackTrace) {
      log('❌ Error showing payment dialog: $e');
      log('Stack trace: $stackTrace');
    } finally {
      // Clear dialog flag
      isNewPaymentDialogOpen.value = false;

      // Clear processing flag
      _isProcessingPayment = false;

      // Small delay before processing next to prevent UI issues
      await Future.delayed(const Duration(milliseconds: 100));

      // Process next payment in queue if any
      if (_paymentQueue.isNotEmpty) {
        log('💳 Processing next payment in queue...');
        _processPaymentQueue();
      } else {
        log('✅ All payments processed. Queue is empty.');
      }
    }
  }
}
