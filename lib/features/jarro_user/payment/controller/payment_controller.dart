import 'package:get/get.dart';
import 'package:upi_india/upi_india.dart';
import 'dart:developer';

class PaymentController extends GetxController {
  var showQr = false.obs;
  late Future<List<UpiApp>> appsFuture;

  final double totalAmount = 1450.50;
  final String restaurantName = "The Jarro Cafe";
  final String tableNumber = "T4";

  @override
  void onInit() {
    super.onInit();
    appsFuture = UpiIndia().getAllUpiApps();
    log("Fetching installed UPI apps...");
  }

  void toggleQrVisibility() {
    showQr.value = !showQr.value;
  }

  Future<void> initiateUpiPayment(UpiApp app) async {
    UpiIndia upi = UpiIndia();
    try {
      UpiResponse response = await upi.startTransaction(
        app: app,
        receiverUpiId: "atin8874@okaxis",
        receiverName: restaurantName,
        transactionRefId: "TXN${DateTime.now().millisecondsSinceEpoch}",
        transactionNote: "Payment for Table $tableNumber",
        amount: totalAmount,
      );
      log("UPI Response: ${response.status}");
    } catch (e) {
      log("Error in UPI Transaction: $e");
    }
  }
}
