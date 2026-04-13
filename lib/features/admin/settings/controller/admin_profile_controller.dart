import 'dart:convert';
import 'package:dio/dio.dart' as dio;

import 'package:vfoods/core/helpers/exports.dart';
import 'package:vfoods/core/models/response_model/auth/login_response.dart';
import 'package:vfoods/core/models/response_model/settings/payment_gst_response.dart';
import '../../../../core/models/response_model/restaurant/common_restaurent.dart';

// Model for dynamic charge item
class ChargeItem {
  final TextEditingController nameCtrl;
  final TextEditingController valueCtrl;
  final Rx<String> type; // 'percentage' or 'amount'
  final RxBool isActive;

  ChargeItem({
    String? name,
    String? value,
    String? chargeType,
    bool? active,
  })  : nameCtrl = TextEditingController(text: name ?? ''),
        valueCtrl = TextEditingController(text: value ?? ''),
        type = (chargeType ?? 'percentage').obs,
        isActive = (active ?? true).obs;

  void dispose() {
    nameCtrl.dispose();
    valueCtrl.dispose();
  }

  Map<String, dynamic> toJson() {
    return {
      "name": nameCtrl.text.trim(),
      "type": type.value,
      "value": num.tryParse(valueCtrl.text.trim()) ?? 0,
      "isActive": isActive.value,
    };
  }
}

class AdminProfileController extends GetxController {
  final apiService = DioClient().apiService;

  final TextEditingController gstNumberCtrl = TextEditingController();
  final TextEditingController upiIdCtrl = TextEditingController();

  bool _isDisposed = false;

  // Profile Edit Controllers
  final TextEditingController usernameCtrl = TextEditingController();
  final TextEditingController emailCtrl = TextEditingController();
  final TextEditingController mobileCtrl = TextEditingController();
  final TextEditingController restaurantNameCtrl = TextEditingController();
  final TextEditingController addressCtrl = TextEditingController();
  final TextEditingController phoneCtrl = TextEditingController();
  final TextEditingController latitudeCtrl = TextEditingController();
  final TextEditingController longitudeCtrl = TextEditingController();

  // Dynamic charges list
  final RxList<ChargeItem> chargesList = <ChargeItem>[].obs;

  final RxList<String> existingQrUrls = <String>[].obs;
  final RxList<PlatformFile> selectedQrImages = <PlatformFile>[].obs;
  final RxList<GstUpiQrConfig> paymentGSTList = <GstUpiQrConfig>[].obs;
  final Rx<CommonRestaurant?> restaurant = Rx<CommonRestaurant?>(null);
  final RxList<PlatformFile> selectedLogo = <PlatformFile>[].obs;
  final RxList<String> existingLogoUrls = <String>[].obs;
  final RxString logoUrl = ''.obs;
  final RxBool is24x7 = false.obs;

  final RxList<Schedule> weekSchedule = <Schedule>[
    Schedule(day: 'Monday', isOpen: false),
    Schedule(day: 'Tuesday', isOpen: false),
    Schedule(day: 'Wednesday', isOpen: false),
    Schedule(day: 'Thursday', isOpen: false),
    Schedule(day: 'Friday', isOpen: false),
    Schedule(day: 'Saturday', isOpen: false),
    Schedule(day: 'Sunday', isOpen: false),
  ].obs;

  // QR Theme Settings
  final RxInt selectedQrThemeIndex = 0.obs;
  // Custom Color - Default to primary
  final Rx<Color> customQrColor = AppColors.primary.obs;
  final Rx<Color> customQrColorEnd = AppColors.primary.withOpacity(0.8).obs;

  final List<List<Color>> qrGradients = [
    // 1. Default Blue/Purple
    [const Color(0xFF1B237D), const Color(0xFF4A4E91), const Color(0xFF9EA1D4)],
    // 2. Red/Orange (Sunset)
    [const Color(0xFFC0392B), const Color(0xFFE74C3C), const Color(0xFFF1C40F)],
    // 3. Green/Teal (Nature)
    [const Color(0xFF117A65), const Color(0xFF1ABC9C), const Color(0xFFA3E4D7)],
    // 4. Dark/Elegant
    [const Color(0xFF2C3E50), const Color(0xFF4D5656), const Color(0xFF95A5A6)],
    // 5. Pink/Magenta (Vibrant)
    [const Color(0xFF880E4F), const Color(0xFFE91E63), const Color(0xFFF48FB1)],
  ];

  void setQrTheme(int index) {
    if (index >= 0 && index < qrGradients.length) {
      selectedQrThemeIndex.value = index;
      GetStorage().write('selectedQrThemeIndex', index);
    }
  }

  void setCustomQrColor(Color colorStart, Color colorEnd) {
    customQrColor.value = colorStart;
    customQrColorEnd.value = colorEnd;
    selectedQrThemeIndex.value = 999; // 999 indicates custom color
    GetStorage().write('selectedQrThemeIndex', 999);
    GetStorage().write('customQrColor', colorStart.value);
    GetStorage().write('customQrColorEnd', colorEnd.value);
  }

  @override
  void onInit() {
    super.onInit();
    final savedIndex = GetStorage().read<int>('selectedQrThemeIndex');
    final savedColor = GetStorage().read<int>('customQrColor');
    final savedColorEnd = GetStorage().read<int>('customQrColorEnd');

    if (savedColor != null) {
      customQrColor.value = Color(savedColor);
    }

    if (savedColorEnd != null) {
      customQrColorEnd.value = Color(savedColorEnd);
    } else if (savedColor != null) {
      // valid fallback
      customQrColorEnd.value = Color(savedColor).withOpacity(0.8);
    }

    if (savedIndex != null) {
      if (savedIndex == 999) {
        selectedQrThemeIndex.value = 999;
      } else if (savedIndex >= 0 && savedIndex < qrGradients.length) {
        selectedQrThemeIndex.value = savedIndex;
      }
    }
  }

  @override
  void onReady() {
    super.onReady();
    // Don't add default charges here - let getPaymentGST handle it
    getPaymentGST(showLoader: false);
    loadRestaurantData();
    initializeProfileControllers();
  }

  @override
  void onClose() {
    // Mark as disposed FIRST so any in-flight async callbacks bail out
    _isDisposed = true;
    // Dispose all charge controllers
    for (var charge in chargesList) {
      charge.dispose();
    }
    chargesList.clear();
    // Dispose profile controllers
    usernameCtrl.dispose();
    emailCtrl.dispose();
    mobileCtrl.dispose();
    restaurantNameCtrl.dispose();
    addressCtrl.dispose();
    phoneCtrl.dispose();
    latitudeCtrl.dispose();
    longitudeCtrl.dispose();
    gstNumberCtrl.dispose();
    upiIdCtrl.dispose();
    super.onClose();
  }

  /// Add default charges (only Service Charge by default)
  void addDefaultCharges() {
    chargesList.add(
      ChargeItem(name: 'Service Charge', value: '0', chargeType: 'percentage'),
    );
  }

  /// Add a new empty charge item
  void addCharge() {
    chargesList.add(ChargeItem());
  }

  /// Remove a charge at specific index
  void removeCharge(int index) {
    if (chargesList.length > 1) {
      chargesList[index].dispose();
      chargesList.removeAt(index);
    } else {
      Helpers.showSnackBar('At least one charge is required');
    }
  }

  /// Load restaurant data from AuthController (from login response)
  void loadRestaurantData() {
    try {
      final authController = Get.find<AuthController>();
      final restaurantData = authController.restaurant.value;

      if (restaurantData != null) {
        restaurant.value = restaurantData;

        // Load logo URL
        if (restaurantData.logoUrl != null &&
            restaurantData.logoUrl!.isNotEmpty) {
          logoUrl.value = restaurantData.logoUrl!;
        }

        if (restaurant.value!.operatingHours != null) {
          is24x7.value = restaurant.value!.operatingHours!.is24x7 ?? false;

          if (restaurant.value!.operatingHours!.schedule != null &&
              restaurant.value!.operatingHours!.schedule!.isNotEmpty) {
            final updatedSchedule = <Schedule>[];

            for (int i = 0; i < weekSchedule.length; i++) {
              final apiSchedule = restaurant.value!.operatingHours!.schedule!
                  .firstWhereOrNull((s) => s.day == weekSchedule[i].day);

              if (apiSchedule != null) {
                updatedSchedule.add(apiSchedule);
              } else {
                updatedSchedule.add(weekSchedule[i]);
              }
            }

            weekSchedule.value = updatedSchedule;
          }
        }
      }
    } catch (e) {
      debugPrint('Error loading restaurant data: $e');
    }
  }

  /// Initialize profile form controllers with current data
  void initializeProfileControllers() {
    try {
      final authController = Get.find<AuthController>();

      // User data
      usernameCtrl.text = authController.user.value?.username ?? '';
      emailCtrl.text = authController.user.value?.email ?? '';
      mobileCtrl.text = authController.user.value?.mobile ?? '';

      // Restaurant data
      restaurantNameCtrl.text = authController.restaurant.value?.name ?? '';
      addressCtrl.text = authController.restaurant.value?.address ?? '';
      phoneCtrl.text = authController.restaurant.value?.phone ?? '';
      latitudeCtrl.text =
          authController.restaurant.value?.latitude?.toString() ?? '';
      longitudeCtrl.text =
          authController.restaurant.value?.longitude?.toString() ?? '';
    } catch (e) {
      debugPrint('Error initializing profile controllers: $e');
    }
  }

  /// Validate profile form fields
  bool validateProfileForm() {
    if (usernameCtrl.text.trim().isEmpty) {
      Helpers.showSnackBar('Please enter your name');
      return false;
    }
    if (emailCtrl.text.trim().isEmpty) {
      Helpers.showSnackBar('Please enter email');
      return false;
    }
    if (mobileCtrl.text.trim().isEmpty) {
      Helpers.showSnackBar('Please enter mobile number');
      return false;
    }
    if (restaurantNameCtrl.text.trim().isEmpty) {
      Helpers.showSnackBar('Please enter restaurant name');
      return false;
    }
    if (addressCtrl.text.trim().isEmpty) {
      Helpers.showSnackBar('Please enter restaurant address');
      return false;
    }
    if (phoneCtrl.text.trim().isEmpty) {
      Helpers.showSnackBar('Please enter restaurant phone');
      return false;
    }

    // Validate latitude if provided
    if (latitudeCtrl.text.trim().isNotEmpty) {
      final latitude = double.tryParse(latitudeCtrl.text.trim());
      if (latitude == null) {
        Helpers.showSnackBar('Please enter a valid latitude');
        return false;
      }
    }

    // Validate longitude if provided
    if (longitudeCtrl.text.trim().isNotEmpty) {
      final longitude = double.tryParse(longitudeCtrl.text.trim());
      if (longitude == null) {
        Helpers.showSnackBar('Please enter a valid longitude');
        return false;
      }
    }

    return true;
  }

  /// Update restaurant working hours via API
  Future<void> updateRestaurantWorkingHours() async {
    Helpers.hideKeyboard();

    try {
      Helpers.showLoading();
      final operatingHoursReq = OperatingHours(
        is24x7: is24x7.value,
        schedule: is24x7.value ? [] : weekSchedule,
      );

      debugPrint('Updating operating hours: ${operatingHoursReq.toJson()}');

      var response = await apiService.updateRestaurantWorkingHours({
        'operatingHours': operatingHoursReq.toJson(),
      });

      debugPrint('Update response received');

      // Update AuthController's restaurant data with the response
      if (response.restaurant != null) {
        final authController = Get.find<AuthController>();
        authController.restaurant.value = response.restaurant;
        authController.restaurant.refresh();
        restaurant.value = response.restaurant;

        // Reload the data to ensure UI is in sync
        loadRestaurantData();
        debugPrint('Restaurant data updated successfully');
      } else if (response.restaurants != null &&
          response.restaurants!.isNotEmpty) {
        // Handle array response
        final authController = Get.find<AuthController>();
        authController.restaurant.value = response.restaurants!.first;
        authController.restaurant.refresh();
        restaurant.value = response.restaurants!.first;
        loadRestaurantData();
        debugPrint('Restaurant data updated from array response');
      }

      Helpers.dismissLoadingWidget();
      Get.back();
      Helpers.showSnackBar(AppStrings.yourDataSavedSuccessfully.tr);
    } catch (e, stackTrace) {
      debugPrint('Error updating operating hours: $e');
      debugPrint('Stack trace: $stackTrace');
      Helpers.dismissLoadingWidget();
      ErrorHandler.handleError(e, stackTrace: stackTrace);
    }
  }

  /// Update individual day schedule
  void updateDaySchedule(int index, Schedule schedule) {
    weekSchedule[index] = schedule;
    weekSchedule.refresh();
  }

  /// Toggle 24/7 mode
  void toggle24x7(bool value) {
    is24x7.value = value;
  }

  // ========================================
  // PAYMENT GST METHODS
  // ========================================

  /// Get payment GST settings
  Future<void> getPaymentGST({bool showLoader = true}) async {
    try {
      if (showLoader) Helpers.showLoading();
      var res = await apiService.getPaymentGST();
      // Bail out if controller was disposed while awaiting
      if (_isDisposed) {
        if (showLoader) Helpers.dismissLoadingWidget();
        return;
      }
      if (res.settings != null) {
        paymentGSTList.clear();
        paymentGSTList.add(res.settings!);
        upiIdCtrl.text = res.settings!.upiId ?? '';
        gstNumberCtrl.text = res.settings!.gstNumber ?? '';

        // Clear existing charges and populate from response
        for (var charge in chargesList) {
          charge.dispose();
        }
        chargesList.clear();

        if (res.settings!.charges != null &&
            res.settings!.charges!.isNotEmpty) {
          for (var charge in res.settings!.charges!) {
            chargesList.add(
              ChargeItem(
                name: charge.name,
                value: charge.value?.toString(),
                chargeType: charge.type,
                active: charge.isActive,
              ),
            );
          }
        } else {
          // If no charges in response, add default
          addDefaultCharges();
        }

        if (res.settings!.upiQrCodeUrl != null &&
            res.settings!.upiQrCodeUrl!.isNotEmpty) {
          existingQrUrls.clear();
          existingQrUrls.add(res.settings!.upiQrCodeUrl!);
        }
      } else {
        // If no settings found, add default charge
        if (chargesList.isEmpty) {
          addDefaultCharges();
        }
      }
      if (showLoader) Helpers.dismissLoadingWidget();
    } catch (e, stackTrace) {
      if (chargesList.isEmpty) {
        addDefaultCharges();
      }
      if (showLoader) Helpers.dismissLoadingWidget();

      if (e is dio.DioException && e.response?.statusCode == 404) {
        return;
      }

      ErrorHandler.handleError(e, stackTrace: stackTrace);
    }
  }

  /// Create/Update payment GST settings
  Future<void> createPaymentGST() async {
    if (_isDisposed) return;
    Helpers.hideKeyboard();
    Helpers.showLoading();

    try {
      dio.MultipartFile? qrMultipartFile;
      List<dio.MultipartFile>? qrCodeParam;

      if (selectedQrImages.isNotEmpty) {
        final qrImage = selectedQrImages.first;

        // For web platform, use bytes
        if (kIsWeb && qrImage.bytes != null) {
          qrMultipartFile = dio.MultipartFile.fromBytes(
            qrImage.bytes!,
            filename: qrImage.name,
          );
        }
        // For mobile/desktop platforms, use file path
        else if (qrImage.path != null) {
          qrMultipartFile = await dio.MultipartFile.fromFile(
            qrImage.path!,
            filename: qrImage.name,
          );
        }

        if (qrMultipartFile != null) {
          qrCodeParam = [qrMultipartFile];
        }
      } else if (existingQrUrls.isEmpty) {
        // User removed the QR image - send empty array to delete it
        qrCodeParam = [];
      }
      // If existingQrUrls is not empty and no new image selected, send null (don't change)

      // Build charges array from dynamic list
      final chargesJsonList =
          chargesList.map((charge) => charge.toJson()).toList();
      final chargesJson = jsonEncode(chargesJsonList);

      final res = await apiService.paymentGST(
        upiIdCtrl.text.trim(),
        gstNumberCtrl.text.trim(),
        chargesJson,
        qrCodeParam,
      );

      if (_isDisposed) return;

      if (res.settings != null) {
        paymentGSTList.clear();
        paymentGSTList.add(res.settings!);

        // Update text fields after successful save
        upiIdCtrl.text = res.settings!.upiId ?? '';
        gstNumberCtrl.text = res.settings!.gstNumber ?? '';

        // Clear and update charges list from response
        for (var charge in chargesList) {
          charge.dispose();
        }
        chargesList.clear();

        if (res.settings!.charges != null &&
            res.settings!.charges!.isNotEmpty) {
          for (var charge in res.settings!.charges!) {
            chargesList.add(
              ChargeItem(
                name: charge.name,
                value: charge.value?.toString(),
                chargeType: charge.type,
                active: charge.isActive,
              ),
            );
          }
        } else {
          // If no charges in response, add default
          addDefaultCharges();
        }

        // Update existing QR image URL and clear selected images
        existingQrUrls.clear();
        if (res.settings!.upiQrCodeUrl != null &&
            res.settings!.upiQrCodeUrl!.isNotEmpty) {
          existingQrUrls.add(res.settings!.upiQrCodeUrl!);
        }
        selectedQrImages.clear();
      }

      Helpers.dismissLoadingWidget();
      Get.back();
      Helpers.showSnackBar(AppStrings.yourDataSavedSuccessfully.tr);
    } catch (e, stackTrace) {
      Helpers.dismissLoadingWidget();
      ErrorHandler.handleError(e, stackTrace: stackTrace);
    }
  }

  // ========================================
  // LOGO UPLOAD METHODS
  // ========================================

  /// Upload restaurant logo
  Future<void> uploadLogo() async {
    // If no new image selected, just close the dialog
    if (selectedLogo.isEmpty) {
      Get.back();
      return;
    }

    Helpers.hideKeyboard();
    Helpers.showLoading();

    try {
      dio.MultipartFile? logoMultipartFile;
      final logoImage = selectedLogo.first;

      // For web platform, use bytes
      if (kIsWeb && logoImage.bytes != null) {
        logoMultipartFile = dio.MultipartFile.fromBytes(
          logoImage.bytes!,
          filename: logoImage.name,
        );
      }
      // For mobile/desktop platforms, use file path
      else if (logoImage.path != null) {
        logoMultipartFile = await dio.MultipartFile.fromFile(
          logoImage.path!,
          filename: logoImage.name,
        );
      }

      if (logoMultipartFile == null) {
        throw Exception('Failed to process image file');
      }

      final res = await apiService.uplodeLogo([logoMultipartFile]);

      // Update AuthController's restaurant data with the response
      if (res.restaurant != null) {
        final authController = Get.find<AuthController>();
        authController.restaurant.value = res.restaurant;
        authController.restaurant.refresh();
        restaurant.value = res.restaurant;

        // Update logo URL
        if (res.restaurant!.logoUrl != null &&
            res.restaurant!.logoUrl!.isNotEmpty) {
          logoUrl.value = res.restaurant!.logoUrl!;
        }

        // Clear selected images after successful upload
        selectedLogo.clear();

        debugPrint('Logo uploaded successfully: ${logoUrl.value}');
      }

      Helpers.dismissLoadingWidget();
      Helpers.showSnackBar(AppStrings.yourDataSavedSuccessfully.tr);
      // Dialog will handle its own closing - removed Get.back()
    } catch (e, stackTrace) {
      debugPrint('Error uploading logo: $e');
      Helpers.dismissLoadingWidget();
      ErrorHandler.handleError(e, stackTrace: stackTrace);
      rethrow; // Rethrow so dialog can catch and handle
    }
  }

  /// Update restaurant profile with user and restaurant information
  Future<void> updateRestaurantProfile() async {
    // Validate form first
    if (!validateProfileForm()) {
      return;
    }

    Helpers.hideKeyboard();
    Helpers.showLoading();

    try {
      // Parse latitude and longitude
      double? latitude;
      double? longitude;

      if (latitudeCtrl.text.trim().isNotEmpty) {
        latitude = double.tryParse(latitudeCtrl.text.trim());
      }

      if (longitudeCtrl.text.trim().isNotEmpty) {
        longitude = double.tryParse(longitudeCtrl.text.trim());
      }

      final body = {
        'username': usernameCtrl.text.trim(),
        'email': emailCtrl.text.trim(),
        'mobile': mobileCtrl.text.trim(),
        'restaurantName': restaurantNameCtrl.text.trim(),
        'address': addressCtrl.text.trim(),
        'phone': phoneCtrl.text.trim(),
        if (latitude != null) 'latitude': latitude,
        if (longitude != null) 'longitude': longitude,
      };

      debugPrint('Updating restaurant profile: $body');

      final res = await apiService.updateRestaurantProfile(body);

      final authController = Get.find<AuthController>();

      // ── User update ────────────────────────────────────────────────────────
      // Prefer API response; fall back to updating current user with form values
      if (res.user != null) {
        authController.user.value = res.user;
      } else if (authController.user.value != null) {
        // Locally patch user with the values we just saved
        final current = authController.user.value!;
        authController.user.value = User(
          id: current.id,
          username: usernameCtrl.text.trim(),
          email: emailCtrl.text.trim(),
          mobile: mobileCtrl.text.trim(),
          role: current.role,
          createdAt: current.createdAt,
          updatedAt: DateTime.now(),
          restaurantId: current.restaurantId,
        );
      }
      authController.user.refresh();
      debugPrint('User data updated successfully');

      // ── Restaurant update ──────────────────────────────────────────────────
      // Prefer API response; fall back to updating current restaurant with form values
      if (res.restaurant != null) {
        authController.restaurant.value = res.restaurant;
        restaurant.value = res.restaurant;
      } else if (authController.restaurant.value != null) {
        // Locally patch restaurant with the values we just saved
        final cur = authController.restaurant.value!;
        final updated = CommonRestaurant(
          id: cur.id,
          name: restaurantNameCtrl.text.trim(),
          address: addressCtrl.text.trim(),
          phone: phoneCtrl.text.trim(),
          ownerId: cur.ownerId,
          latitude: latitude ?? cur.latitude,
          longitude: longitude ?? cur.longitude,
          status: cur.status,
          logoUrl: cur.logoUrl,
          operatingHours: cur.operatingHours,
          createdAt: cur.createdAt,
          updatedAt: DateTime.now(),
          v: cur.v,
        );
        authController.restaurant.value = updated;
        restaurant.value = updated;
      }
      authController.restaurant.refresh();
      loadRestaurantData();
      initializeProfileControllers();
      debugPrint('Restaurant data updated successfully');

      Helpers.dismissLoadingWidget();
      Get.back();
      Helpers.showSnackBar(AppStrings.yourDataSavedSuccessfully.tr);
    } catch (e, stackTrace) {
      debugPrint('Error updating restaurant profile: $e');
      debugPrint('Stack trace: $stackTrace');
      Helpers.dismissLoadingWidget();
      ErrorHandler.handleError(e, stackTrace: stackTrace);
    }
  }
}
