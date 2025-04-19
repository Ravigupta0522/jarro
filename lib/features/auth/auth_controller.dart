import 'package:flutter/foundation.dart';
import 'package:vfoods/core/helpers/exports.dart';
import 'package:vfoods/core/models/request_model/auth/login_request.dart';
import 'package:vfoods/features/auth/view/login.dart';
import 'package:vfoods/services/network/error_handler.dart';

class AuthController extends GetxController {
  final apiService = DioClient().apiService;

  TextEditingController userNameCtrl =
      TextEditingController(text: kDebugMode ? "hardoi_kitchen" : null);
  TextEditingController passwordCtrl =
      TextEditingController(text: kDebugMode ? "hardoi_kitchen" : null);
  RxBool isPasswordVisible = false.obs;

  @override
  void onReady() {
    super.onReady();
    Future.delayed(const Duration(microseconds: 1), () {
      checkLoginStatus();
    });
  }

  void checkLoginStatus() {
    if (StorageService().accessToken == null) {
      Get.offAll(() => const LoginScreen());
    } else {
      Get.offAll(() => const DashboardScreen());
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
      if (res.token != null) {
        StorageService().setAccessToken(res.token!);
        StorageService().setCredentials([request.username, request.password]);
        checkLoginStatus();
      }
    } catch (e) {
      Helpers.dismissLoadingWidget();
      ErrorHandler.handleError(e);
    }
  }

  Future<String?> refreshToken() async {
    try {
      var cred = StorageService().credentials;
      if (cred == null) {
        logOut();
        return null;
      }
      var request = LoginRequest(
        username: cred.first.trim(),
        password: cred.last.trim(),
      );
      var res = await apiService.login(request);
      if (res.token != null) {
        StorageService().setAccessToken(res.token!);
        return res.token;
      }
    } catch (e) {
      ErrorHandler.handleError(e);
    }
    return null;
  }

  void logOut() {
    StorageService().clearStorage();
    checkLoginStatus();
  }
}
