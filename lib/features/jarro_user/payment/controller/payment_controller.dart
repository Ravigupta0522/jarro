import 'dart:typed_data';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:vfoods/core/helpers/app_helpers.dart';
import 'package:vfoods/features/jarro_user/jarro_home/controller/order_history_controller.dart';
import 'package:vfoods/features/jarro_user/jarro_home/controller/user_order_controller.dart';
import 'package:vfoods/services/socket/user_socket_service.dart';
import 'package:vfoods/features/jarro_user/payment/services/qr_code_service.dart';

class PaymentController extends GetxController {
  final orderHistoryController = Get.find<OrderHistoryController>();
  final userOrderController = Get.find<UserOrderController>();
  RxBool isProcessing = false.obs;
  Rx<double> totalAmount = 0.0.obs;
  final GlobalKey qrKey = GlobalKey();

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
    } else {
      // Fallback: Use socket order if order history is empty
      final socketOrder = UserSocketService.instance.currentOrder.value;
      if (socketOrder != null) {
        totalAmount.value = (socketOrder.amount ?? 0).toDouble();
      }
    }
  }

  /// Capture QR code as image
  Future<Uint8List?> _captureQrImage() async {
    return await QrCodeService.captureWidget(qrKey);
  }

  /// Download QR code
  Future<void> downloadQr() async {
    isProcessing.value = true;

    try {
      final imageBytes = await _captureQrImage();
      if (imageBytes == null) {
        Helpers.showSnackBar("Failed to capture QR code");
        return;
      }

      final success = await QrCodeService.downloadQrCode(imageBytes);

      if (success) {
        Helpers.showSnackBar(
            "QR code downloaded successfully in your gallery ");
      } else {
        Helpers.showSnackBar("Failed to download QR code");
      }
    } catch (e) {
      Helpers.showSnackBar("Failed to download QR code");
    } finally {
      isProcessing.value = false;
    }
  }

  /// Share QR code
  Future<void> shareQr() async {
    isProcessing.value = true;

    try {
      final imageBytes = await _captureQrImage();
      if (imageBytes == null) {
        Helpers.showSnackBar("Failed to capture QR code");
        return;
      }

      final success = await QrCodeService.shareQrCode(imageBytes);

      if (!success) {
        Helpers.showSnackBar("Failed to share QR code");
      }
    } catch (e) {
      Helpers.showSnackBar("Failed to share QR code");
    } finally {
      isProcessing.value = false;
    }
  }
}
