import 'package:vfoods/core/helpers/exports.dart';
import 'package:vfoods/core/models/request_model/user_feedback/user_feedback_req.dart';
import 'package:vfoods/core/models/request_model/users/place_order_request.dart';
import 'package:vfoods/features/jarro_user/jarro_home/controller/order_history_controller.dart';

class FeedbackController extends GetxController {
  final apiService = DioClient().apiService;

  OrderHistoryController get orderHistoryCtrl =>
      Get.find<OrderHistoryController>();

  final featureRequestController = TextEditingController();
  final commentsController = TextEditingController();
  final foodQuality = 0.obs;
  final foodTaste = 0.obs;
  final serviceQuality = 0.obs;
  final cleanliness = 0.obs;
  final valueForMoney = 0.obs;
  final deliverySpeed = 0.obs;
  final overallRating = 0.obs;

  @override
  void onClose() {
    featureRequestController.dispose();
    commentsController.dispose();
    super.onClose();
  }

  Future<void> submitFeedback() async {
    try {
      if (orderHistoryCtrl.orderHistory.isEmpty) {
        Helpers.showSnackBar('No recent orders found');
        return;
      }

      final latestOrder = orderHistoryCtrl.orderHistory.first;

      if (latestOrder.id == null || latestOrder.restaurantId?.id == null) {
        Helpers.showSnackBar('Invalid order data');
        return;
      }

      Helpers.hideKeyboard();
      Helpers.showLoading();
      final request = UserFeedbackRequest(
        user: UserInfo(
          name: orderHistoryCtrl.userName ?? '',
          mobile: orderHistoryCtrl.userMobile ?? '',
        ),
        orderId: latestOrder.id!,
        restaurantId: latestOrder.restaurantId!.id!,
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
      await apiService.submitUserFeedback(request);
      Helpers.dismissLoadingWidget();
      Get.back();
      Helpers.showSnackBar('Thank you for your feedback!');
      _resetForm();
    } catch (e, stackTrace) {
      Helpers.dismissLoadingWidget();
      ErrorHandler.handleError(e, stackTrace: stackTrace);
    }
  }

  void _resetForm() {
    featureRequestController.clear();
    commentsController.clear();
    foodQuality.value = 0;
    foodTaste.value = 0;
    serviceQuality.value = 0;
    cleanliness.value = 0;
    valueForMoney.value = 0;
    deliverySpeed.value = 0;
    overallRating.value = 0;
  }
}
