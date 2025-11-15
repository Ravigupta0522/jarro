import 'package:get/get.dart';
import 'package:vfoods/core/models/response_model/user_order/socket_user_model.dart';
import 'package:vfoods/features/jarro_user/payment/widgets/payment_launcher.dart';

class PaymentController extends GetxController {
  final SocketUserOrderStatus order;

  PaymentController(this.order);

  RxBool isProcessing = false.obs;

  /// UPI pay action
  Future<void> payNow(String upiId) async {
    final amount = order.amount?.toString() ?? "0";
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
