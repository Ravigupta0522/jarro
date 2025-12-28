import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:dio/dio.dart';
import 'package:vfoods/core/models/request_model/user_feedback/user_feedback_req.dart';
import 'package:vfoods/services/network/api_service.dart';
import 'package:vfoods/features/jarro_user/jarro_home/controller/user_order_controller.dart';
import 'package:vfoods/services/storage_service.dart';

class FeedbackController extends GetxController {
  late final ApiService _apiService;

  @override
  void onInit() {
    super.onInit();
    // Initialize ApiService with Dio instance
    final dio = Dio();
    _apiService = ApiService(dio);
  }

  // Text Controllers
  final nameController = TextEditingController();
  final mobileController = TextEditingController();
  final featureRequestController = TextEditingController();
  final commentsController = TextEditingController();

  // Rating Values
  final foodQuality = 0.obs;
  final foodTaste = 0.obs;
  final serviceQuality = 0.obs;
  final cleanliness = 0.obs;
  final valueForMoney = 0.obs;
  final deliverySpeed = 0.obs;
  final overallRating = 0.obs;

  // State Management
  final isLoading = false.obs;
  final isSubmitted = false.obs;

  // Order Details
  String? orderId;
  String? restaurantId;

  /// Auto-fill user information from UserOrderController or StorageService
  void _autoFillUserInfo() {
    try {
      // Try to get from UserOrderController first
      if (Get.isRegistered<UserOrderController>()) {
        final userOrderController = Get.find<UserOrderController>();

        if (userOrderController.userNameController.text.isNotEmpty) {
          nameController.text = userOrderController.userNameController.text;
        }

        if (userOrderController.userMobileController.text.isNotEmpty) {
          mobileController.text = userOrderController.userMobileController.text;
        }
      }

      // Fallback to StorageService if fields are still empty
      if (nameController.text.isEmpty) {
        final storedName = StorageService().userFullName;
        if (storedName != null && storedName.isNotEmpty) {
          nameController.text = storedName;
        }
      }

      if (mobileController.text.isEmpty) {
        final storedMobile = StorageService().userMobile;
        if (storedMobile != null && storedMobile.isNotEmpty) {
          mobileController.text = storedMobile;
        }
      }
    } catch (e) {
      // Silent fail - user can manually enter info
    }
  }

  @override
  void onClose() {
    nameController.dispose();
    mobileController.dispose();
    featureRequestController.dispose();
    commentsController.dispose();
    super.onClose();
  }

  void setOrderDetails({String? orderId, String? restaurantId}) {
    this.orderId = orderId;
    this.restaurantId = restaurantId;

    // Auto-fill user information when order details are set
    _autoFillUserInfo();
  }

  Future<void> submitFeedback() async {
    // Validation
    if (nameController.text.trim().isEmpty) {
      _showError('Please enter your name');
      return;
    }

    if (mobileController.text.trim().length != 10) {
      _showError('Please enter a valid 10-digit mobile number');
      return;
    }

    if (overallRating.value == 0) {
      _showError('Please provide an overall rating');
      return;
    }

    isLoading.value = true;

    try {
      final request = UserFeedbackRequest(
        user: User(
          mobile: mobileController.text.trim(),
          name: nameController.text.trim(),
        ),
        restaurantId: restaurantId ?? "67ccd3ce0ecd779af0229be9",
        orderId: orderId ?? "694ff79c129d5b9dcfa99a5c",
        foodQuality: foodQuality.value,
        foodTaste: foodTaste.value,
        serviceQuality: serviceQuality.value,
        cleanliness: cleanliness.value,
        valueForMoney: valueForMoney.value,
        deliverySpeed: deliverySpeed.value,
        overallRating: overallRating.value,
        featureRequest: featureRequestController.text.trim().isEmpty
            ? null
            : featureRequestController.text.trim(),
        comments: commentsController.text.trim().isEmpty
            ? null
            : commentsController.text.trim(),
      );

      final response = await _apiService.submitUserFeedback(request);

      if (response.success == true) {
        isSubmitted.value = true;
        _showSuccess('Thank you for your feedback!');
      } else {
        _showError(response.message ?? 'Failed to submit feedback');
      }
    } catch (e) {
      _showError('An error occurred: ${e.toString()}');
    } finally {
      isLoading.value = false;
    }
  }

  void resetForm() {
    nameController.clear();
    mobileController.clear();
    featureRequestController.clear();
    commentsController.clear();
    foodQuality.value = 0;
    foodTaste.value = 0;
    serviceQuality.value = 0;
    cleanliness.value = 0;
    valueForMoney.value = 0;
    deliverySpeed.value = 0;
    overallRating.value = 0;
    isSubmitted.value = false;
    isLoading.value = false;
  }

  void _showError(String message) {
    Get.snackbar(
      'Error',
      message,
      snackPosition: SnackPosition.BOTTOM,
      backgroundColor: Color(0xFFEF4444),
      colorText: Colors.white,
      icon: Icon(Icons.error_outline, color: Colors.white),
      margin: EdgeInsets.all(16),
      borderRadius: 12,
      duration: Duration(seconds: 3),
    );
  }

  void _showSuccess(String message) {
    Get.snackbar(
      'Success',
      message,
      snackPosition: SnackPosition.BOTTOM,
      backgroundColor: Color(0xFF10B981),
      colorText: Colors.white,
      icon: Icon(Icons.check_circle_outline, color: Colors.white),
      margin: EdgeInsets.all(16),
      borderRadius: 12,
      duration: Duration(seconds: 3),
    );
  }
}
