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

// Observable variables to manage UI state and store API responses
  final RxBool isOtpSent =
      false.obs; // Controls visibility of OTP field and Verify button
  final RxString currentOtpToken =
      ''.obs; // Stores the otpToken from the "send OTP" response
  final RxString currentIv =
      ''.obs; // Stores the iv from the "send OTP" response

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

  @override
  void onInit() {
    super.onInit();
    // You might want to clear previous state if the user navigates here
    // resetState();
  }

  /// Sends an OTP to the provided email address for password reset.
  void sendForgetOtp() async {
    Helpers.hideKeyboard();
    Helpers.showLoading();

    try {
      if (emailCtrl.text.trim().isEmpty) {
        Helpers.dismissLoadingWidget();
        ErrorHandler.handleError("Please enter your email address.");
        return;
      }

      // Call your API service to send the OTP.
      // This response should contain otpToken and iv.
      // Example: final sendOtpResponse = await apiService.sendForgetPasswordOtp(emailCtrl.text.trim());
      // Dummy response for illustration:
      final sendOtpResponse = CreateSendeOtpResponse(
        message: "OTP sent to your email!",
        otpToken: "some_generated_otp_token_from_server",
        iv: "some_generated_iv_from_server",
      );

      Helpers.dismissLoadingWidget();

      if (sendOtpResponse.message != null) {
        // Store the token and IV in the controller's observable state
        currentOtpToken.value = sendOtpResponse.otpToken ?? '';
        currentIv.value = sendOtpResponse.iv ?? '';

        // Update UI state to show the OTP input field and verify button
        isOtpSent.value = true;
        Helpers.showSnackBar(
            sendOtpResponse.message ?? "OTP sent successfully!");

        // Optionally, clear the email field after sending OTP if you want to.
        // emailCtrl.clear();
      } else {
        ErrorHandler.handleError(
            sendOtpResponse.message ?? "Failed to send OTP.");
      }
    } catch (e) {
      Helpers.dismissLoadingWidget();
      ErrorHandler.handleError(e);
    }
  }

  /// Verifies the OTP entered by the user.
  /// Uses the otpToken and iv stored in the controller's state.
  void verifyOtp() async {
    Helpers.hideKeyboard();
    Helpers.showLoading();

    try {
      if (otpCtrl.text.trim().isEmpty) {
        Helpers.dismissLoadingWidget();
        ErrorHandler.handleError("Please enter the OTP.");
        return;
      }

      // Ensure otpToken and iv are available from the previous step
      if (currentOtpToken.isEmpty || currentIv.isEmpty) {
        Helpers.dismissLoadingWidget();
        ErrorHandler.handleError(
            "OTP session expired or not initiated. Please re-send OTP.");
        return;
      }

      // Create the request using the stored otpToken and iv
      var request = CreateVerifyOtpRequest(
        enteredOtp: otpCtrl.text.trim(),
        otpToken: currentOtpToken.value,
        iv: currentIv.value,
      );

      // Call your API service to verify the OTP.
      // Example: final verifyOtpResponse = await apiService.verifyOtp(request);
      // Dummy response for illustration:
      final verifyOtpResponse = CreateSendeOtpResponse(
        // Simulate correct OTP
        message:
            otpCtrl.text.trim() == "123456" ? "OTP verified!" : "Invalid OTP.",
        otpToken: "new_password_reset_token_xyz_from_server",
      );

      Helpers.dismissLoadingWidget();

      if (verifyOtpResponse.message != null) {
        Helpers.showSnackBar(
            verifyOtpResponse.message ?? "OTP verified successfully!");
        // Navigate to the reset password screen, passing the verification token
        Get.offAllNamed('/reset_password',
            arguments: {'verificationToken': verifyOtpResponse.otpToken});

        // Reset controller state after successful verification and navigation
        resetState();
      } else {
        ErrorHandler.handleError(
            verifyOtpResponse.message ?? "Failed to verify OTP.");
      }
    } catch (e) {
      Helpers.dismissLoadingWidget();
      ErrorHandler.handleError(e);
    }
  }

  /// Resets all relevant state variables in the controller.
  void resetState() {
    emailCtrl.clear();
    otpCtrl.clear();
    isOtpSent.value = false;
    currentOtpToken.value = '';
    currentIv.value = '';
  }

  @override
  void onClose() {
    emailCtrl.dispose();
    otpCtrl.dispose();
    super.onClose();
  }

  void sendForgetOtp2() async {
    Helpers.hideKeyboard(); // Hide the keyboard
    Helpers.showLoading(); // Show a loading indicator

    try {
      if (emailCtrl.text.trim().isEmpty) {
        Helpers.dismissLoadingWidget();
        // You might want a more specific error message here, e.g., using a SnackBar
        ErrorHandler.handleError("Please enter your email address.");
        return;
      }

      var request = CreateSendeOtpRequest(
        email: emailCtrl.text.trim(),
      );

      // Assuming your apiService has a method for sending OTP
      var res = await apiService.createSendOtp(request);

      Helpers.dismissLoadingWidget(); // Dismiss the loading indicator

      if (res.message != null) {
        // Assuming your API response has a 'success' flag
        // OTP sent successfully.
        // You might want to navigate to an OTP verification screen here,
        // or show a success message.
        Helpers.showSnackBar(
            "OTP sent to your email!"); // Example success message
        // Example navigation: Get.to(() => OtpVerificationScreen(email: emailCtrl.text.trim()));
      } else {
        // Handle cases where the API call was successful but the server
        // indicated an issue (e.g., email not found).
        ErrorHandler.handleError(res.message ?? "Failed to send OTP.");
      }
    } catch (e) {
      Helpers.dismissLoadingWidget(); // Dismiss loading on error
      ErrorHandler.handleError(e); // Handle the error (e.g., network issues)
    }
  }

  // You might want to add a method to clear the controller's text
  void resetController() {
    emailCtrl.clear();
  }

  @override
  void dispose() {
    emailCtrl.dispose();
    super.dispose();
  }

  // // This method will be called after the user enters the OTP
  // void verifyOtp({required String otpToken, required String iv}) async {
  //   Helpers.hideKeyboard(); // Hide the keyboard
  //   Helpers.showLoading(); // Show a loading indicator

  //   try {
  //     if (otpCtrl.text.trim().isEmpty) {
  //       Helpers.dismissLoadingWidget();
  //       ErrorHandler.handleError("Please enter the OTP.");
  //       return;
  //     }

  //     // Create the request object using the provided model
  //     var request = CreateVerifyOtpRequest(
  //       enteredOtp: otpCtrl.text.trim(),
  //       otpToken: otpToken, // This comes from the previous send OTP response
  //       iv: iv, // This comes from the previous send OTP response
  //     );

  //     var res = await apiService.createVerifyOtp(request);

  //     Helpers.dismissLoadingWidget(); // Dismiss the loading indicator

  //     if (res.message != null) {

  //       Helpers.showSnackBar("OTP verified successfully!");
  //     } else {
  //       // Handle cases where the API call was successful but the server
  //       // indicated an issue (e.g., incorrect OTP, expired OTP).
  //       ErrorHandler.handleError(res.message ?? "Failed to verify OTP.");
  //     }
  //   } catch (e) {
  //     Helpers.dismissLoadingWidget(); // Dismiss loading on error
  //     ErrorHandler.handleError(e); // Handle the error (e.g., network issues)
  //   }
  // }
}
