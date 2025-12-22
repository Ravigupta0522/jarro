import 'package:dio/dio.dart' as dio;

import 'package:vfoods/core/helpers/exports.dart';
import 'package:vfoods/core/models/response_model/settings/payment_gst_response.dart';
import '../../../../core/models/response_model/restaurant/common_restaurent.dart';

class AdminProfileController extends GetxController {
  final apiService = DioClient().apiService;

  final TextEditingController gstNumberCtrl = TextEditingController();
  final TextEditingController gstPercentageCtrl = TextEditingController();
  final TextEditingController upiIdCtrl = TextEditingController();
  final RxList<String> existingQrUrls = <String>[].obs;
  final RxList<PlatformFile> selectedQrImages = <PlatformFile>[].obs;
  final RxList<GstUpiQrConfig> paymentGSTList = <GstUpiQrConfig>[].obs;
  final Rx<CommonRestaurent?> restaurant = Rx<CommonRestaurent?>(null);
  final RxList<PlatformFile> selectedLogo = <PlatformFile>[].obs;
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

  @override
  void onReady() {
    super.onReady();
    getPaymentGST();
    loadRestaurantData();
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
        restaurant.value = response.restaurant;

        // Reload the data to ensure UI is in sync
        loadRestaurantData();
        debugPrint('Restaurant data updated successfully');
      } else if (response.restaurants != null &&
          response.restaurants!.isNotEmpty) {
        // Handle array response
        final authController = Get.find<AuthController>();
        authController.restaurant.value = response.restaurants!.first;
        restaurant.value = response.restaurants!.first;
        loadRestaurantData();
        debugPrint('Restaurant data updated from array response');
      }

      Helpers.dismissLoadingWidget();
      Helpers.showSnackBar(AppStrings.yourDataSavedSuccessfully);
    } catch (e, stackTrace) {
      debugPrint('Error updating operating hours: $e');
      debugPrint('Stack trace: $stackTrace');
      Helpers.dismissLoadingWidget();
      ErrorHandler.handleError(e);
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
  Future<void> getPaymentGST() async {
    try {
      Helpers.showLoading();
      var res = await apiService.getPaymentGST();
      if (res.settings != null) {
        paymentGSTList.clear();
        paymentGSTList.add(res.settings!);
        upiIdCtrl.text = res.settings!.upiId ?? '';
        gstNumberCtrl.text = res.settings!.gstNumber ?? '';
        gstPercentageCtrl.text = res.settings!.cgstPercentage?.toString() ?? '';
        if (res.settings!.upiQrCodeUrl != null &&
            res.settings!.upiQrCodeUrl!.isNotEmpty) {
          existingQrUrls.clear();
          existingQrUrls.add(res.settings!.upiQrCodeUrl!);
        }
      }
      Helpers.dismissLoadingWidget();
    } catch (e) {
      Helpers.dismissLoadingWidget();
      ErrorHandler.handleError(e);
    }
  }

  /// Create/Update payment GST settings
  Future<void> createPaymentGST() async {
    Helpers.hideKeyboard();
    Helpers.showLoading();

    try {
      dio.MultipartFile? qrMultipartFile;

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
      }

      final res = await apiService.paymentGST(
        upiIdCtrl.text.trim(),
        gstNumberCtrl.text.trim(),
        int.tryParse(gstPercentageCtrl.text.trim()) ?? 0,
        int.tryParse(gstPercentageCtrl.text.trim()) ?? 0,
        qrMultipartFile != null ? [qrMultipartFile] : null,
      );

      if (res.settings != null) {
        paymentGSTList.clear();
        paymentGSTList.add(res.settings!);

        // Update text fields and image after successful save
        upiIdCtrl.text = res.settings!.upiId ?? '';
        gstNumberCtrl.text = res.settings!.gstNumber ?? '';
        gstPercentageCtrl.text = res.settings!.cgstPercentage?.toString() ?? '';

        // Update existing QR image URL and clear selected images
        if (res.settings!.upiQrCodeUrl != null &&
            res.settings!.upiQrCodeUrl!.isNotEmpty) {
          existingQrUrls.clear();
          existingQrUrls.add(res.settings!.upiQrCodeUrl!);
          selectedQrImages.clear();
        }
      }

      Helpers.dismissLoadingWidget();
      Helpers.showSnackBar(AppStrings.yourDataSavedSuccessfully);
    } catch (e) {
      Helpers.dismissLoadingWidget();
      ErrorHandler.handleError(e);
    }
  }

  // ========================================
  // LOGO UPLOAD METHODS
  // ========================================

  /// Upload restaurant logo
  Future<void> uploadLogo() async {
    if (selectedLogo.isEmpty) {
      Helpers.showSnackBar('Please select a logo image');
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
      Helpers.showSnackBar(AppStrings.yourDataSavedSuccessfully);
      Get.back(); // Close the dialog
    } catch (e) {
      debugPrint('Error uploading logo: $e');
      Helpers.dismissLoadingWidget();
      ErrorHandler.handleError(e);
    }
  }
}
