import 'package:flutter/foundation.dart';
import 'package:vfoods/core/helpers/exports.dart';
import 'package:vfoods/core/models/request_model/auth/login_request.dart';
import 'package:vfoods/core/models/response_model/auth/login_response.dart';
import 'package:vfoods/features/auth/view/login.dart';
import 'package:vfoods/services/network/error_handler.dart';
import 'package:vfoods/services/socket_service.dart';

class AuthController extends GetxController {
  final apiService = DioClient().apiService;

  TextEditingController userNameCtrl =
      TextEditingController(text: kDebugMode ? "hardoi_kitchen" : null);
  TextEditingController passwordCtrl =
      TextEditingController(text: kDebugMode ? "hardoi_kitchen" : null);
  RxBool isPasswordVisible = false.obs;
  Rx<User?> user = Rx<User?>(null);

  @override
  void onReady() {
    super.onReady();
    Future.delayed(const Duration(microseconds: 1), () {
      checkLoginStatus();
    });
  }

  void checkLoginStatus({bool isFirstTime = false}) {
    if (StorageService().accessToken == null) {
      Get.offAll(() => const LoginScreen());
    } else {
      if (!isFirstTime) {
        signIn(isLoggedInUser: true);
      }

      Get.offAll(() => const DashboardScreen());
    }
  }

  void signIn({bool isLoggedInUser = false}) async {
    Helpers.hideKeyboard();
    try {
      if (isLoggedInUser) {
        List<String> cred = StorageService().credentials!;
        userNameCtrl.text = cred.first;
        passwordCtrl.text = cred.last;
      } else {
        Helpers.showLoading();
      }
      var request = LoginRequest(
        username: userNameCtrl.text.trim(),
        password: passwordCtrl.text.trim(),
      );
      var res = await apiService.login(request);
      if (res.token != null) {
        StorageService().setAccessToken(res.token!);
        user(res.user);
        if (isLoggedInUser) {
          if (SocketService.instance.isConnected.isFalse) {
            SocketService.instance.connect();
          }

          return;
        }
        StorageService().setCredentials([request.username, request.password]);
        checkLoginStatus(isFirstTime: true);
        resetControllers();
      }
    } catch (e) {
      Helpers.dismissLoadingWidget();
      ErrorHandler.handleError(e);
    }
  }

  void resetControllers() {
    userNameCtrl.clear();
    passwordCtrl.clear();
    isPasswordVisible.value = false;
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
