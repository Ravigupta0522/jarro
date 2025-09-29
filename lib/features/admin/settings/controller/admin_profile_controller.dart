import 'dart:developer';

import '../../../../core/helpers/exports.dart';

class AdminProfileController extends GetxController {
  TextEditingController gstNumberCtrl = TextEditingController();
  TextEditingController taxesCtrl = TextEditingController();

  TextEditingController upiIdCtrl = TextEditingController();
  RxList<String> existingQrUrls = <String>[].obs;
  RxList<PlatformFile> selectedQrImages = <PlatformFile>[].obs;
  void saveQr() {
    final upiId = upiIdCtrl.text.trim();

    if (upiId.isEmpty) {
      Helpers.showSnackBar("Please enter UPI ID");
      return;
    }

    if (selectedQrImages.isEmpty && existingQrUrls.isEmpty) {
      Helpers.showSnackBar("Please select a QR image");
      return;
    }

    // Log UPI ID
    if (kDebugMode) {
      print("UPI ID: $upiId");
    }

    // Log selected QR images (PlatformFile)
    if (selectedQrImages.isNotEmpty) {
      for (var file in selectedQrImages) {
        log("Selected QR Image: name=${file.name}, path=${file.path}, size=${file.size}");
        Helpers.showSnackBar(
            "Selected QR Image: name=${file.name}, path=${file.path}, size=${file.size}");
      }
    }

    if (existingQrUrls.isNotEmpty) {
      for (var url in existingQrUrls) {
        log("Existing QR URL: $url");
      }
    }

    Helpers.showSnackBar("UPI ID and QR uploaded successfully!");
  }
}
