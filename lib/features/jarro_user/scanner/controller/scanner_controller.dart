import 'package:flutter/foundation.dart';
import 'package:get/get.dart';
import 'package:mobile_scanner/mobile_scanner.dart';

class ScannerController extends GetxController {
  final MobileScannerController cameraController = MobileScannerController();
  RxBool frontCamera = false.obs;
  RxBool torchOn = false.obs;

  void onDetect(BarcodeCapture capture) {
    final List<Barcode> barcodes = capture.barcodes;

    if (barcodes.isNotEmpty) {
      final String code = barcodes.first.rawValue ?? "No data";

      logHighlighted("📌 QR Code Scanned: $code");

      Get.back(result: code);
    }
  }

  void logHighlighted(String message) {
    const String reset = "\x1B[0m";
    const String green = "\x1B[32m";
    const String bold = "\x1B[1m";
    debugPrint("$green$bold$message$reset");
  }

  void switchCamera() {
    cameraController.switchCamera();
    frontCamera.value = !frontCamera.value;
  }

  void toggleTorch() {
    cameraController.toggleTorch();
    torchOn.value = !torchOn.value;
  }

  @override
  void onClose() {
    cameraController.dispose();
    super.onClose();
  }
}
