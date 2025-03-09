import 'package:vfoods/core/helpers/exports.dart';
import 'package:vfoods/core/models/request_model/auth/login_request.dart';
import 'package:vfoods/features/auth/view/login.dart';
import 'package:vfoods/services/network/error_handler.dart';

class AuthController extends GetxController {
  final apiService = DioClient().apiService;

  TextEditingController userNameCtrl = TextEditingController();
  TextEditingController passwordCtrl = TextEditingController();
  RxBool isPasswordVisible = false.obs;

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

  void onSigninTap() async {
    Helpers.hideKeyboard();
    try {
      Helpers.showLoading();
      var request = LoginRequest(
        username: userNameCtrl.text.trim(),
        password: passwordCtrl.text.trim(),
      );
      var res = await apiService.login(request);
    } catch (e) {
      ErrorHandler.handle(e);
    }
    // Get.to(() => const DashboardScreen(),
    //     binding: BindingsBuilder.put(
    //       () => DashboardController(),
    //     ));
  }
}
