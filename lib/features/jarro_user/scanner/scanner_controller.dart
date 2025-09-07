import 'package:mobile_scanner/mobile_scanner.dart';
import '../../../core/helpers/exports.dart';

class ScannerController extends GetxController {
  final MobileScannerController cameraController = MobileScannerController();
  RxBool frontCamera = false.obs;
  RxBool torchOn = false.obs;

  // Prevent repeated scans
  bool _isProcessing = false;

  @override
  void onInit() {
    super.onInit();
    logHighlighted("🔹 QR Scanner is ready!");
  }

  void onDetect(BarcodeCapture capture) async {
    if (_isProcessing) return;
    _isProcessing = true;

    final barcodes = capture.barcodes;
    if (barcodes.isNotEmpty) {
      final code = barcodes.first.rawValue ?? "No data";

      // Vibrate the phone
      HapticFeedback.vibrate();

      // Show bottom message
      Get.snackbar(
        "Scan Successful",
        "QR Code detected",
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: Colors.green.withOpacity(0.8),
        colorText: Colors.white,
        margin: const EdgeInsets.all(16),
        duration: const Duration(seconds: 2),
      );

      logHighlighted("📌 QR Code Scanned: $code");

      await Future.delayed(const Duration(milliseconds: 800));

      Get.back(result: code);
    }

    _isProcessing = false;
  }

  void logHighlighted(String message) {
    const reset = "\x1B[0m";
    const green = "\x1B[32m";
    const bold = "\x1B[1m";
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
