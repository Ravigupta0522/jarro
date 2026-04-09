import 'dart:developer';
import 'package:vfoods/core/helpers/exports.dart';
import 'package:vfoods/services/local_db_service.dart';
import 'package:vfoods/core/models/request_model/auth/forget_pass_request.dart';
import 'package:vfoods/core/models/request_model/auth/send_otp_request.dart';
import 'package:vfoods/core/models/request_model/auth/login_request.dart';
import 'package:vfoods/core/models/request_model/auth/verify_otp_requset.dart';
import 'package:vfoods/core/models/response_model/auth/send_otp_response.dart';
import 'package:vfoods/core/models/response_model/auth/login_response.dart';
import 'package:vfoods/features/admin/auth/view/login.dart';
import 'package:vfoods/features/admin/auth/view/set_new_password.dart';
import 'package:vfoods/features/jarro_user/jarro_home/jarro_home.dart';
import 'package:vfoods/features/jarro_user/jarro_home/controller/user_order_controller.dart';
import 'package:vfoods/features/admin/menu/menu_controller.dart';
import 'package:vfoods/features/admin/orders/controller/admin_order_controller.dart';
import 'package:vfoods/features/admin/manual_bill/controller/manual_bill_controller.dart';
import 'package:vfoods/features/admin/tables/controller/tables_controller.dart';
import 'package:vfoods/features/admin/admin_payments/controller/payments_controller.dart';
import 'package:vfoods/features/admin/analytics/controller/analytics_controller.dart';
import 'package:vfoods/features/admin/subscription/controller/subscription_controller.dart';
import 'package:vfoods/features/admin/feedback/controller/admin_feedback_controller.dart';
import 'package:vfoods/features/admin/settings/controller/admin_profile_controller.dart';

import '../../../core/models/response_model/auth/auth_banner_response.dart';
import '../../../core/models/response_model/restaurant/common_restaurent.dart';

class AuthController extends GetxController {
  final apiService = DioClient().apiService;

  // TextEditingController userNameCtrl =
  //     TextEditingController(text: "hardoi_kitchen");
  // TextEditingController passwordCtrl =
  //     TextEditingController(text: "hardoi_kitchen");
  TextEditingController emailCtrl = TextEditingController();
  TextEditingController userNameCtrl = TextEditingController();
  TextEditingController passwordCtrl = TextEditingController();
  TextEditingController newPasswordCtrl = TextEditingController();
  TextEditingController confirmPasswordCtrl = TextEditingController();
  TextEditingController otpCtrl = TextEditingController();
  RxBool isPasswordVisible = false.obs;
  RxBool rememberMe = false.obs;
  Rx<User?> user = Rx<User?>(null);
  Rx<Subscription?> subscriptionUser = Rx<Subscription?>(null);
  Rx<CommonRestaurant?> restaurant = Rx<CommonRestaurant?>(null);
  Rx<PaymentSettings?> paymentSettings = Rx<PaymentSettings?>(null);
  Rx<SendOtpResponse?> otpResponse = Rx<SendOtpResponse?>(null);
  Rx<Banners?> banners = Rx<Banners?>(null);
  String forgotPasswordToken = '';
  RxBool loading = true.obs;
  bool isUserMode = false;

  @override
  void onReady() {
    super.onReady();
    // Only fetch banners in admin mode (when prmData is null)
    if (Get.find<DashboardController>().prmData == null) {
      getBanners();
    }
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
      Get.offAll(() => const JarroHomeScreen(),
          binding: BindingsBuilder.put(() => UserOrderController()));
    } else {
      checkLoginStatus();
    }
  }

  void getBanners() async {
    final syncController = Get.find<SyncController>();
    try {
      loading(true);

      // 1. Load from local database first
      final localData = await LocalDatabaseService.instance.getBanners();
      if (localData != null) {
        final res = AuthBanerResponse.fromJson(localData);
        banners(res.banners);
        syncController.setStatus(SyncStatus.partiallySynced);
      }

      // 2. Fetch from API
      if (syncController.isOnline) {
        syncController.setStatus(SyncStatus.syncing);
        var res = await apiService.getBanners();
        banners(res.banners);

        // 3. Save to local database
        await LocalDatabaseService.instance.saveBanners(res.toJson());
        syncController.setStatus(SyncStatus.synced);
      }
    } catch (e, stackTrace) {
      log("❌ getBanners error: $e");
      syncController.setStatus(SyncStatus.offline);
      ErrorHandler.handleError(e, stackTrace: stackTrace);
    } finally {
      loading(false);
    }
  }

  void checkLoginStatus({bool isFirstTime = false}) {
    if (StorageService().accessToken == null) {
      Get.offAll(() => const LoginScreen());
    } else {
      if (!isFirstTime) {
        signIn(isLoggedInUser: true);
      }
      loadLocalProfile();
      initializeAdminControllers();
      Get.offAll(() => const AdminDashboardScreen());
    }
  }

  void loadLocalProfile() async {
    final localData = await LocalDatabaseService.instance.getUserProfile();
    if (localData != null) {
      final res = LoginResponse.fromJson(localData);
      user(res.user);
      subscriptionUser(res.subscription);
      restaurant(res.restaurant);
      paymentSettings(res.paymentSettings);
    }
  }

  void initializeAdminControllers() {
    Get.put(AdminOrderController(), permanent: true);
    Get.put(AppMenuController(), permanent: true);
    Get.find<DashboardController>().initializeController();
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
        // Clear old data first to prevent mixing of user sessions
        user.value = null;
        subscriptionUser.value = null;
        restaurant.value = null;
        paymentSettings.value = null;

        // Set new data
        StorageService().setAccessToken(res.token!);
        user(res.user);
        subscriptionUser(res.subscription);
        restaurant(res.restaurant);
        paymentSettings(res.paymentSettings);

        // Save to Sembast for offline access
        await LocalDatabaseService.instance.saveUserProfile(res.toJson());

        // Initialize AdminSocketService if not already registered
        // Only if we are in ADMIN mode (prmData is null)
        final prmData = Get.find<DashboardController>().prmData;
        if (prmData == null) {
          if (!Get.isRegistered<AdminSocketService>()) {
            Get.put(AdminSocketService(), permanent: true);
          }

          if (AdminSocketService.instance.isConnected.isFalse) {
            AdminSocketService.instance.initialize();
          }
        }

        if (isLoggedInUser) {
          return;
        }

        // Dismiss loading widget before navigation
        Helpers.dismissLoadingWidget();

        StorageService().setCredentials([request.username, request.password]);
        checkLoginStatus(isFirstTime: true);
        resetControllers();
      }
    } catch (e, stackTrace) {
      Helpers.dismissLoadingWidget();
      ErrorHandler.handleError(e, stackTrace: stackTrace);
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
        // Update all user data along with token
        StorageService().setAccessToken(res.token!);
        user(res.user);
        subscriptionUser(res.subscription);
        restaurant(res.restaurant);
        paymentSettings(res.paymentSettings);
        return res.token;
      }
    } catch (e, stackTrace) {
      ErrorHandler.handleError(e, stackTrace: stackTrace);
    }
    return null;
  }

  void logOut() async {
    // Disconnect socket
    if (Get.isRegistered<AdminSocketService>()) {
      AdminSocketService.instance.disconnect();
    }

    // Reset Dashboard State
    if (Get.isRegistered<DashboardController>()) {
      var dash = Get.find<DashboardController>();
      dash.selectedScreen(HomeScreenType.dashboard);
      dash.inventoryData.value = null;
    }

    // Delete controllers to ensure fresh state on next login
    Get.delete<AdminOrderController>(force: true);
    Get.delete<AppMenuController>(force: true);
    Get.delete<CategoriesController>(force: true);
    Get.delete<ManualBillController>(force: true);
    Get.delete<TablesController>(force: true);
    Get.delete<AdminPaymentsController>(force: true);
    Get.delete<AnalyticsController>(force: true);
    Get.delete<SubscriptionController>(force: true);
    Get.delete<AdminFeedbackController>(force: true);
    Get.delete<AdminProfileController>(force: true);

    user.value = null;
    subscriptionUser.value = null;
    restaurant.value = null;
    paymentSettings.value = null;
    banners.value = null;
    otpResponse.value = null;
    forgotPasswordToken = '';

    // Clear Sembast local database
    await LocalDatabaseService.instance.clearAll();

    StorageService().clearStorage();
    resetControllers();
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
    } catch (e, stackTrace) {
      Helpers.dismissLoadingWidget();
      ErrorHandler.handleError(e, stackTrace: stackTrace);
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
      forgotPasswordToken = res.token ?? "";
      Get.to(() => const SetNewPasswordScreen());
      resetAllControllers();
    } catch (e, stackTrace) {
      Helpers.dismissLoadingWidget();
      ErrorHandler.handleError(e, stackTrace: stackTrace);
    }
  }

  void forgotPassword() async {
    Helpers.hideKeyboard();
    Helpers.showLoading();
    try {
      var request = ForgetPasswordRequest(
        password: newPasswordCtrl.text.trim(),
        token: forgotPasswordToken,
      );
      var res = await apiService.forgotPassword(request);
      Helpers.dismissLoadingWidget();
      Get.dialog(ConfirmationDialog(
        onConfirm: () => Get.offAll(() => const LoginScreen()),
        message: '${AppStrings.passwordChangedMessage.tr} ${res.password}',
        confirmText: AppStrings.ok.tr,
      ));
    } catch (e, stackTrace) {
      Helpers.dismissLoadingWidget();
      ErrorHandler.handleError(e, stackTrace: stackTrace);
    }
  }

  bool get hasActiveSubscription =>
      subscriptionUser.value != null &&
      subscriptionUser.value?.type != null &&
      subscriptionUser.value!.type!.isNotEmpty;

  /// Get complete login response from individual fields
  LoginResponse? get loginResponse {
    if (user.value == null) return null;

    return LoginResponse(
      token: StorageService().accessToken,
      user: user.value,
      subscription: subscriptionUser.value,
      restaurant: restaurant.value,
      paymentSettings: paymentSettings.value,
    );
  }

  void resetAllControllers() {
    emailCtrl.clear();
    otpCtrl.clear();
    newPasswordCtrl.clear();
    confirmPasswordCtrl.clear();
    otpResponse.value = null;
  }

  @override
  void onClose() {
    emailCtrl.dispose();
    otpCtrl.dispose();
    newPasswordCtrl.dispose();
    confirmPasswordCtrl.dispose();
    super.onClose();
  }
}
