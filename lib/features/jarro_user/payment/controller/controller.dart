import 'package:get/get.dart';
import 'package:vfoods/core/models/response_model/user_order/socket_user_model.dart';
import 'package:vfoods/features/jarro_user/jarro_home/controller/order_history_controller.dart';
import 'package:vfoods/features/jarro_user/payment/widgets/payment_launcher.dart';

class PaymentController extends GetxController {
  final SocketUserOrderStatus order;
  final OrderHistoryController orderHistoryController;

  PaymentController(this.order, this.orderHistoryController);

  RxBool isProcessing = false.obs;
  Rx<double> totalAmount = 0.0.obs;

  @override
  void onInit() {
    super.onInit();
    _calculateTotalAmount();
  }

  /// Calculate total amount from order history
  void _calculateTotalAmount() {
    if (orderHistoryController.orderHistory.isNotEmpty) {
      final latestOrder = orderHistoryController.orderHistory.first;
      totalAmount.value = latestOrder.charges?.grandTotal ?? 0.0;
      print('🔥 Payment Controller - Total Amount: ${totalAmount.value}');
      print(
          '🔥 Order History Length: ${orderHistoryController.orderHistory.length}');
      print('🔥 Grand Total: ${latestOrder.charges?.grandTotal}');
    } else {
      // Fallback: Use socket order amount if order history is empty
      totalAmount.value = (order.amount ?? 0).toDouble();
      print(
          '⚠️ Order History is empty! Using socket amount: ${totalAmount.value}');
    }
  }

  /// UPI pay action
  Future<void> payNow(String upiId) async {
    final amount = totalAmount.value.toStringAsFixed(2);
    final name = "Jarro";

    final url = "upi://pay?pa=$upiId&pn=$name&am=$amount&cu=INR";

    isProcessing.value = true;
    final launched = await launchUpi(url);
    isProcessing.value = false;

    if (!launched) {
      Get.snackbar("Error", "Unable to open UPI app");
    }
  }
}
