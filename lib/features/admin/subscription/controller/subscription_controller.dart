import 'dart:developer';
import 'package:vfoods/services/local_db_service.dart';
import '../../../../core/helpers/exports.dart';
import '../../../../core/models/response_model/subscription/get_subscription_response.dart';

class SubscriptionController extends GetxController {
  final apiService = DioClient().apiService;

  RxList<SubscriptionPlans> subscriptionPlans = <SubscriptionPlans>[].obs;
  Rx<PlanDetails?> subscriptionPlanDetails = Rx<PlanDetails?>(null);
  Rx<Recommendations?> recommendations = Rx<Recommendations?>(null);

  RxBool isLoading = false.obs;

  @override
  void onReady() {
    super.onReady();
    getSubscriptionPlans();
  }

  Future<void> getSubscriptionPlans() async {
    final syncController = Get.find<SyncController>();
    try {
      isLoading.value = true;
      
      // Load from local store first
      final localData = await LocalDatabaseService.instance.getSubscriptionPlans();
      if (localData != null) {
        final res = GetSubscriptionResponse.fromJson(localData);
        _handleSubscriptionResponse(res);
        syncController.setStatus(SyncStatus.partiallySynced);
      }

      if (syncController.isOnline) {
        syncController.setStatus(SyncStatus.syncing);
        final res = await apiService.getSubscriptionPlans();
        _handleSubscriptionResponse(res);
        await LocalDatabaseService.instance.saveSubscriptionPlans(res.toJson());
        syncController.setStatus(SyncStatus.synced);
      }
    } catch (e) {
      log("❌ Exception fetching subscription plans: $e");
      syncController.setStatus(SyncStatus.offline);
    } finally {
      isLoading.value = false;
    }
  }

  void _handleSubscriptionResponse(GetSubscriptionResponse res) {
    subscriptionPlans.assignAll(res.plans ?? []);
    subscriptionPlanDetails.value = res.planDetails;
    recommendations.value = res.recommendations;
  }
}
