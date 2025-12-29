import 'dart:developer';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:vfoods/core/helpers/exports.dart';
import 'package:vfoods/core/models/request_model/user_feedback/user_feedback_req.dart';
import 'package:vfoods/features/jarro_user/jarro_home/controller/user_order_controller.dart';
import 'package:vfoods/services/storage_service.dart';

class FeedbackController extends GetxController {
  final apiService = DioClient().apiService;

  // Text Controllers
  TextEditingController nameController = TextEditingController();
  TextEditingController mobileController = TextEditingController();
  TextEditingController featureRequestController = TextEditingController();
  TextEditingController commentsController = TextEditingController();

  // Rating Values
  final foodQuality = 0.obs;
  final foodTaste = 0.obs;
  final serviceQuality = 0.obs;
  final cleanliness = 0.obs;
  final valueForMoney = 0.obs;
  final deliverySpeed = 0.obs;
  final overallRating = 0.obs;

  // State Management
  RxBool loading = false.obs;
  RxBool isSubmitted = false.obs;

  // Order Details
  String? orderId;
  String? restaurantId;

  /// ----------------- Helper Methods -----------------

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

      log("User info auto-filled: ${nameController.text}, ${mobileController.text}");
    } catch (e) {
      log("Error auto-filling user info: $e");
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

    log("Order details set - OrderID: $orderId, RestaurantID: $restaurantId");
  }

  /// ----------------- API Calls -----------------

  void submitFeedback() async {
    if (nameController.text.trim().isEmpty ||
        mobileController.text.trim().length != 10 ||
        overallRating.value == 0) {
      if (nameController.text.trim().isEmpty) {
        Helpers.showSnackBar('Please enter your name');
      } else if (mobileController.text.trim().length != 10) {
        Helpers.showSnackBar('Please enter a valid 10-digit mobile number');
      } else {
        Helpers.showSnackBar('Please provide an overall rating');
      }
      return;
    }

    Helpers.hideKeyboard();
    try {
      Helpers.showLoading();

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

      var res = await apiService.submitUserFeedback(request);

      Helpers.dismissLoadingWidget();
      if (res.success == true) {
        isSubmitted.value = true;
        resetForm();
        Get.back();
        Helpers.showSnackBar(res.message ?? 'Thank you for your feedback!');

        log("Feedback submitted successfully");
      }
    } catch (e) {
      Helpers.dismissLoadingWidget();
      ErrorHandler.handleError(e);
    }
  }

  /// ----------------- Reset -----------------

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
    loading.value = false;
  }
}
