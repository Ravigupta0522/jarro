import 'package:flutter/foundation.dart';
import 'package:vfoods/core/common/widgets/confirmation_dialog.dart';
import 'package:vfoods/core/helpers/exports.dart';
import 'package:vfoods/core/models/request_model/auth/forget_pass_request.dart';
import 'package:vfoods/core/models/request_model/auth/send_otp_request.dart';
import 'package:vfoods/core/models/request_model/auth/login_request.dart';
import 'package:vfoods/core/models/request_model/auth/verify_otp_requset.dart';
import 'package:vfoods/core/models/response_model/auth/send_otp_response.dart';
import 'package:vfoods/core/models/response_model/auth/login_response.dart';
import 'package:vfoods/features/auth/view/login.dart';
import 'package:vfoods/features/auth/view/set_new_password.dart';
import 'package:vfoods/features/user_features/menu_list/menu_list_screen.dart';
import 'package:vfoods/features/user_features/user_order_controller.dart';

import '../../core/models/response_model/auth/auth_banner_response.dart';

class AuthController extends GetxController {
  final apiService = DioClient().apiService;
  TextEditingController userNameCtrl =
      TextEditingController(text: kDebugMode ? "hardoi_kitchen" : null);
  TextEditingController emailCtrl = TextEditingController();
  TextEditingController passwordCtrl =
      TextEditingController(text: kDebugMode ? "hardoi_kitchen" : null);
  TextEditingController newPasswordctrl = TextEditingController();
  TextEditingController confirmPasswordctrl = TextEditingController();
  TextEditingController otpCtrl = TextEditingController();
  RxBool isPasswordVisible = false.obs;
  Rx<User?> user = Rx<User?>(null);
  Rx<SendeOtpResponse?> otpResponse = Rx<SendeOtpResponse?>(null);
  Rx<Banners?> banners = Rx<Banners?>(null);
  String forgotPasswordtoken = '';
  RxBool loading = true.obs;
  bool isUserMode = false;

  @override
  void onReady() {
    super.onReady();
    getBanners();
    Future.delayed(const Duration(seconds: 1), checkForQueryParameters);
  }

  // checkAppMode() {
  //   isUserMode = const String.fromEnvironment('IS_ADMIN') == 'false';
  //   if (isUserMode) {
  //     Get.to(() => const MenuListScreen());
  //   } else {
  //     checkLoginStatus();
  //   }
  // }

  void checkForQueryParameters() {
    if (Get.find<DashboardController>().prmData != null) {
      Get.offAll(() => const MenuListScreen(),
          binding: BindingsBuilder.put(() => UserOrderController()));
    } else {
      checkLoginStatus();
    }
  }

  void getBanners() async {
    try {
      loading(true);
      var res = await apiService.getBanners();
      banners(res.banners);
      loading(false);
    } catch (e) {
      loading(false);
      ErrorHandler.handleError(e);
    }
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
      Helpers.showSnackBar(res.message ?? ""); // Use the message from the API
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
        email: emailCtrl.text.trim(),
        enteredOtp: otpCtrl.text.trim(),
        otpToken: otpResponse()!.otpToken!,
        iv: otpResponse()!.iv!,
      );
      var res = await apiService.createVerifyOtp(request);
      Helpers.dismissLoadingWidget();
      Helpers.showSnackBar(res.message ?? "");
      forgotPasswordtoken = res.token ?? "";
      Get.to(() => const SetNewPasswordScreen());
      resetAllControllers();
    } catch (e) {
      Helpers.dismissLoadingWidget();
      ErrorHandler.handleError(e);
    }
  }

  void forgotPassword() async {
    Helpers.hideKeyboard();
    Helpers.showLoading();
    try {
      var request = ForgetPasswordRequest(
        password: newPasswordctrl.text.trim(),
        token: forgotPasswordtoken,
      );
      var res = await apiService.forgotPassword(request);
      Helpers.dismissLoadingWidget();
      Get.dialog(ConfirmationDialog(
        onConfirm: () => Get.offAll(() => const LoginScreen()),
        message: '${AppStrings.passwordChangedMessage} ${res.password}',
        confirmText: AppStrings.ok,
      ));
    } catch (e) {
      Helpers.dismissLoadingWidget();
      ErrorHandler.handleError(e);
    }
  }

  void resetAllControllers() {
    emailCtrl.clear();
    otpCtrl.clear();
    newPasswordctrl.clear();
    confirmPasswordctrl.clear();
    otpResponse.value = null;
  }

  @override
  void onClose() {
    emailCtrl.dispose();
    otpCtrl.dispose();
    newPasswordctrl.dispose();
    confirmPasswordctrl.dispose();
    super.onClose();
  }
}
