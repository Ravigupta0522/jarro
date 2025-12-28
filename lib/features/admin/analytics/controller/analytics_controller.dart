import 'dart:developer';
import 'package:intl/intl.dart';
import 'package:vfoods/core/helpers/exports.dart';
import 'package:vfoods/core/models/response_model/analytics/analytics_dashboard_res.dart';

class AnalyticsController extends GetxController {
  final apiService = DioClient().apiService;
  final RxBool isLoading = false.obs;
  RxInt totalItem = 0.obs,
      totalPage = 0.obs,
      currentPage = 1.obs,
      limit = 20.obs;

  Rx<AnalyticsDashboardResponse?> dashboardResponse =
      Rx<AnalyticsDashboardResponse?>(null);
  Rx<DateTimeRange?> selectedDateRange = Rx<DateTimeRange?>(
    DateTimeRange(
      start: DateTime(DateTime.now().year, DateTime.now().month, 1),
      end: DateTime.now(),
    ),
  );

  @override
  void onInit() {
    super.onInit();
    fetchDashboard();
  }

  Future<void> fetchDashboard({
    String? startDate,
    String? endDate,
  }) async {
    try {
      isLoading.value = true;
      final response = await apiService.getAnalyticsDashboard(
        startDate: startDate,
        endDate: endDate,
      );
      dashboardResponse.value = response;
      log("Fetched dashboard summary: ${response.message}");
    } catch (e) {
      log("Error fetching dashboard: $e");
      Get.snackbar("Error", e.toString());
    } finally {
      isLoading.value = false;
    }
  }

  void updateDateRange(DateTimeRange range) {
    selectedDateRange.value = range;
    fetchDashboard(
      startDate: DateFormat('yyyy-MM-dd').format(range.start),
      endDate: DateFormat('yyyy-MM-dd').format(range.end),
    );
  }
}
