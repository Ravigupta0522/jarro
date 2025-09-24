import 'dart:developer';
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
    try {
      isLoading.value = true;
      final res = await apiService.getSubscriptionPlans();

      subscriptionPlans.assignAll(res.plans ?? []);
      subscriptionPlanDetails.value = res.planDetails;
      recommendations.value = res.recommendations;
    } catch (e) {
      log("❌ Exception fetching subscription plans: $e");
    } finally {
      isLoading.value = false;
    }
  }
}
