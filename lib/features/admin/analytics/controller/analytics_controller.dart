import 'dart:developer';
import 'package:intl/intl.dart';
import 'package:vfoods/core/helpers/exports.dart';
import 'package:vfoods/services/local_db_service.dart';
import 'package:vfoods/core/models/response_model/analytics/analytics_dashboard_res.dart';
import 'package:vfoods/core/models/response_model/analytics/menu_analysis.dart';
import 'package:vfoods/core/models/response_model/analytics/revenue_analytics.dart';
import 'package:vfoods/core/models/response_model/analytics/order_analytics.dart';
import 'package:vfoods/core/models/response_model/analytics/payment_stats.dart';
import 'package:vfoods/core/models/response_model/analytics/hourly_trends.dart';

class AnalyticsController extends GetxController {
  final apiService = DioClient().apiService;
  final RxBool isLoading = false.obs;
  final RxBool isMenuLoading = false.obs;
  final RxBool isRevenueLoading = false.obs;
  final RxBool isOrderLoading = false.obs;
  final RxBool isPaymentLoading = false.obs;
  final RxBool isHourlyLoading = false.obs;
  RxInt totalItem = 0.obs,
      totalPage = 0.obs,
      currentPage = 1.obs,
      limit = 20.obs;

  Rx<AnalyticsDashboardResponse?> dashboardResponse =
      Rx<AnalyticsDashboardResponse?>(null);
  Rx<MenuAnalysis?> menuAnalysisResponse = Rx<MenuAnalysis?>(null);
  Rx<RevenueAnalytics?> revenueAnalyticsResponse = Rx<RevenueAnalytics?>(null);
  Rx<OrderAnalytics?> orderAnalyticsResponse = Rx<OrderAnalytics?>(null);
  Rx<PaymentStats?> paymentStatsResponse = Rx<PaymentStats?>(null);
  Rx<HourlyTrends?> hourlyTrendsResponse = Rx<HourlyTrends?>(null);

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
    fetchMenuPerformance();
    fetchRevenueAnalytics();
    fetchOrderAnalytics();
    fetchPaymentStats();
    fetchHourlyTrends();
  }

  Future<void> fetchDashboard({
    String? startDate,
    String? endDate,
  }) async {
    final syncController = Get.find<SyncController>();
    try {
      isLoading.value = true;
      
      // Load local data first
      if (startDate == null && endDate == null) {
        final localData = await LocalDatabaseService.instance.getAnalyticsDashboard();
        if (localData != null) {
          dashboardResponse.value = AnalyticsDashboardResponse.fromJson(localData);
          syncController.setStatus(SyncStatus.partiallySynced);
        }
      }

      if (syncController.isOnline) {
        syncController.setStatus(SyncStatus.syncing);
        final response = await apiService.getAnalyticsDashboard(
          startDate: startDate,
          endDate: endDate,
        );
        dashboardResponse.value = response;
        
        if (startDate == null && endDate == null) {
          await LocalDatabaseService.instance.saveAnalyticsDashboard(response.toJson());
        }
        syncController.setStatus(SyncStatus.synced);
        log("Fetched dashboard summary: ${response.message}");
      }
    } catch (e) {
      log("Error fetching dashboard: $e");
      if (dashboardResponse.value == null) {
        Get.snackbar("Error", e.toString());
      }
      syncController.setStatus(SyncStatus.offline);
    } finally {
      isLoading.value = false;
    }
  }

  Future<void> fetchMenuPerformance({
    String? startDate,
    String? endDate,
    int? limit = 10,
  }) async {
    try {
      isMenuLoading.value = true;
      final response = await apiService.getMenuPerformance(
        startDate: startDate,
        endDate: endDate,
        limit: limit,
      );
      menuAnalysisResponse.value = response;
      log("Fetched menu performance: ${response.message}");
    } catch (e) {
      log("Error fetching menu performance: $e");
      Get.snackbar("Error", e.toString());
    } finally {
      isMenuLoading.value = false;
    }
  }

  Future<void> fetchRevenueAnalytics({
    String? startDate,
    String? endDate,
    String groupBy = 'day',
  }) async {
    try {
      isRevenueLoading.value = true;
      final response = await apiService.getRevenueAnalytics(
        startDate: startDate,
        endDate: endDate,
        groupBy: groupBy,
      );
      revenueAnalyticsResponse.value = response;
      log("Fetched revenue analytics: ${response.message}");
    } catch (e) {
      log("Error fetching revenue analytics: $e");
      Get.snackbar("Error", e.toString());
    } finally {
      isRevenueLoading.value = false;
    }
  }

  Future<void> fetchOrderAnalytics({
    String? startDate,
    String? endDate,
    String groupBy = 'day',
  }) async {
    try {
      isOrderLoading.value = true;
      final response = await apiService.getOrderAnalytics(
        startDate: startDate,
        endDate: endDate,
        groupBy: groupBy,
      );
      orderAnalyticsResponse.value = response;
      log("Fetched order analytics: ${response.message}");
    } catch (e) {
      log("Error fetching order analytics: $e");
      Get.snackbar("Error", e.toString());
    } finally {
      isOrderLoading.value = false;
    }
  }

  Future<void> fetchPaymentStats({
    String? startDate,
    String? endDate,
  }) async {
    try {
      isPaymentLoading.value = true;
      final response = await apiService.getPaymentStats(
        startDate: startDate,
        endDate: endDate,
      );
      paymentStatsResponse.value = response;
      log("Fetched payment stats: ${response.message}");
    } catch (e) {
      log("Error fetching payment stats: $e");
      Get.snackbar("Error", e.toString());
    } finally {
      isPaymentLoading.value = false;
    }
  }

  Future<void> fetchHourlyTrends({
    String? startDate,
    String? endDate,
  }) async {
    try {
      isHourlyLoading.value = true;
      final response = await apiService.getHourlyTrends(
        startDate: startDate,
        endDate: endDate,
      );
      hourlyTrendsResponse.value = response;
      log("Fetched hourly trends: ${response.message}");
    } catch (e) {
      log("Error fetching hourly trends: $e");
      Get.snackbar("Error", e.toString());
    } finally {
      isHourlyLoading.value = false;
    }
  }

  void updateDateRange(DateTimeRange range) {
    selectedDateRange.value = range;
    final startDate = DateFormat('yyyy-MM-dd').format(range.start);
    final endDate = DateFormat('yyyy-MM-dd').format(range.end);

    fetchDashboard(startDate: startDate, endDate: endDate);
    fetchMenuPerformance(startDate: startDate, endDate: endDate);
    fetchRevenueAnalytics(startDate: startDate, endDate: endDate);
    fetchOrderAnalytics(startDate: startDate, endDate: endDate);
    fetchPaymentStats(startDate: startDate, endDate: endDate);
    fetchHourlyTrends(startDate: startDate, endDate: endDate);
  }
}
