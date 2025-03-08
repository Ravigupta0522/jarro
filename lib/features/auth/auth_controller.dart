import 'package:vfoods/core/helpers/exports.dart';
import 'package:vfoods/features/auth/view/login.dart';

class AuthController extends GetxController {
  @override
  void onReady() {
    super.onReady();
    checkLoginStatus();
  }

  void checkLoginStatus() {
    if (StorageService().accessToken == null) {
      Future.delayed(const Duration(microseconds: 1), () {
        Get.offAll(() => const LoginScreen());
      });
    }
  }

  void onSigninTap() {
    Get.to(() => const DashboardScreen(),
        binding: BindingsBuilder.put(
          () => DashboardController(),
        ));
  }
}
