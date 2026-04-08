import 'package:vfoods/core/helpers/exports.dart';
import 'package:vfoods/services/local_db_service.dart';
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

  Rx<feedback_model.Stats?> stats = Rx<feedback_model.Stats?>(null);

  @override
  void onReady() {
    super.onReady();
    getUserFeedback();
  }

  Future<void> getUserFeedback() async {
    final syncController = Get.find<SyncController>();
    try {
      loading(true);

      // Load from local store first
      final localData = await LocalDatabaseService.instance.getFeedback();
      if (localData != null) {
        final res = feedback_model.UserFeedbackResponse.fromJson(localData);
        _handleFeedbackResponse(res);
        syncController.setStatus(SyncStatus.partiallySynced);
      }

      if (syncController.isOnline) {
        syncController.setStatus(SyncStatus.syncing);
        var res = await apiService.getUserFeedback(
          page: currentPage(),
          limit: limit(),
        );

        _handleFeedbackResponse(res);
        await LocalDatabaseService.instance.saveFeedback(res.toJson());
        syncController.setStatus(SyncStatus.synced);
      }
    } catch (e, stackTrace) {
      if (feedbackList.isEmpty) {
        ErrorHandler.handleError(e, stackTrace: stackTrace);
      }
      syncController.setStatus(SyncStatus.offline);
    } finally {
      loading(false);
    }
  }

  void _handleFeedbackResponse(feedback_model.UserFeedbackResponse res) {
    feedbackList(res.data?.feedbacks ?? []);
    stats(res.data?.stats);
    totalItem(res.data?.pagination?.totalCount ?? 0);
    totalPage(res.data?.pagination?.totalPages ?? 0);
    currentPage(res.data?.pagination?.page ?? 1);
    limit(res.data?.pagination?.limit ?? 20);
  }
}
