import 'package:vfoods/core/helpers/exports.dart';

class AuthController extends GetxController {
  @override
  void onReady() {
    super.onReady();
  }

  void checkLoginStatus() {
    if (StorageService().accessToken == null) {
      Future.delayed(Duration(seconds: 2), () {
        // Get.offAll();
      });
    }
  }
}
