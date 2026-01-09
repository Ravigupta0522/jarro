import 'dart:developer';
import 'package:vfoods/core/helpers/exports.dart';
import 'package:vfoods/core/models/response_model/user_feedback/user_feedback_response.dart'
    as feedback_model;

class AdminFeedbackController extends GetxController {
  final apiService = DioClient().apiService;

  RxList<feedback_model.Feedback> feedbackList =
      RxList<feedback_model.Feedback>();

  RxBool loading = true.obs;

  RxInt totalItem = 0.obs,
      totalPage = 0.obs,
      currentPage = 1.obs,
      limit = 20.obs;

  // Stats from API
  Rx<feedback_model.Stats?> stats = Rx<feedback_model.Stats?>(null);

  @override
  void onReady() {
    super.onReady();
    getUserFeedback();
  }

  /// ----------------- API Calls -----------------

  Future<void> getUserFeedback() async {
    try {
      loading(true);

      var res = await apiService.getUserFeedback(
        page: currentPage(),
        limit: limit(),
      );

      feedbackList(res.data?.feedbacks ?? []);
      stats(res.data?.stats);
      totalItem(res.data?.pagination?.totalCount ?? 0);
      totalPage(res.data?.pagination?.totalPages ?? 0);
      currentPage(res.data?.pagination?.page ?? 1);
      limit(res.data?.pagination?.limit ?? 20);
      loading(false);

      log("Feedback fetched: ${feedbackList.length}");
    } catch (e, stackTrace) {
      loading(false);
      ErrorHandler.handleError(e, stackTrace: stackTrace);
    }
  }
}
