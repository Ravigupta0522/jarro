import 'package:flutter/foundation.dart';
import 'package:vfoods/core/helpers/exports.dart';
import 'package:vfoods/core/models/request_model/auth/forget_request.dart';
import 'package:vfoods/core/models/request_model/auth/login_request.dart';
import 'package:vfoods/core/models/request_model/auth/verify_password_requset.dart';
import 'package:vfoods/core/models/response_model/auth/create_forget_response.dart';
import 'package:vfoods/core/models/response_model/auth/login_response.dart';
import 'package:vfoods/features/auth/view/login.dart';
import 'package:vfoods/services/network/error_handler.dart';
import 'package:vfoods/services/socket_service.dart';

class AuthController extends GetxController {
  final apiService = DioClient().apiService;
  TextEditingController emailCtrl =
      TextEditingController(text: kDebugMode ? "hardoi_kitchen" : null);
  TextEditingController otpCtrl =
      TextEditingController(text: kDebugMode ? "hardoi_kitchen" : null);
  TextEditingController userNameCtrl =
      TextEditingController(text: kDebugMode ? "hardoi_kitchen" : null);
  TextEditingController passwordCtrl =
      TextEditingController(text: kDebugMode ? "hardoi_kitchen" : null);
  RxBool isPasswordVisible = false.obs;
  Rx<User?> user = Rx<User?>(null);
  Rx<SendeOtpResponse?> otpResponse = Rx<SendeOtpResponse?>(null);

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
        if (SocketService.instance.isConnected.isFalse) {
          SocketService.instance.initialize();
        }
        if (isLoggedInUser) {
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

// send otp
  void sendForgetOtp() async {
    Helpers.hideKeyboard();
    Helpers.showLoading();

    try {
      var request = SendeOtpRequest(email: emailCtrl.text.trim());
      var res = await apiService.createSendOtp(request);

      Helpers.dismissLoadingWidget();
      otpResponse(res);
      Helpers.showSnackBar(res.message!); // Use the message from the API
    } catch (e) {
      Helpers.dismissLoadingWidget();
      ErrorHandler.handleError(e);
    }
  }

  /// verify otp
  void verifyOtp() async {
    Helpers.hideKeyboard();
    Helpers.showLoading();
    try {
      var request = CreateVerifyOtpRequest(
        enteredOtp: otpCtrl.text.trim(),
        otpToken: otpResponse()!.otpToken!,
        iv: otpResponse()!.iv!,
      );
      var res = await apiService.createVerifyOtp(request);
      Helpers.dismissLoadingWidget();
      if (res.status == true) {
        Helpers.showSnackBar(res.message ?? "OTP verified successfully!");
        Get.offAll(() => const DashboardScreen());

        resetAllControllers();
      } else {
        ErrorHandler.handleError(
            res.message ?? "Failed to verify OTP. Please try again.");
      }
    } catch (e) {
      Helpers.dismissLoadingWidget();
      ErrorHandler.handleError(e);
    }
  }

  void resetAllControllers() {
    emailCtrl.clear();
    otpCtrl.clear();
    otpResponse.value = null;
  }

  @override
  void onClose() {
    emailCtrl.dispose();
    otpCtrl.dispose();
    super.onClose();
  }
}
