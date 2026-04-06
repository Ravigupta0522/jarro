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
      if (startDate == null && endDate == null) {
        final localData = await LocalDatabaseService.instance.getAnalyticsDashboard();
        if (localData != null) {
          dashboardResponse.value = AnalyticsDashboardResponse.fromJson(localData);
          syncController.setStatus(SyncStatus.partiallySynced);
          isLoading.value = false; // Hide main loading immediately as we have data
        }
      }

      if (syncController.isOnline) {
        syncController.setStatus(SyncStatus.syncing);
        final response = await apiService.getAnalyticsDashboard(startDate: startDate, endDate: endDate);
        dashboardResponse.value = response;
        if (startDate == null && endDate == null) {
          await LocalDatabaseService.instance.saveAnalyticsDashboard(response.toJson());
        }
        syncController.setStatus(SyncStatus.synced);
      }
    } catch (e) {
      log("Error fetching dashboard: $e");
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
    final syncController = Get.find<SyncController>();
    try {
      isMenuLoading.value = true;
      if (startDate == null && endDate == null) {
        final localData = await LocalDatabaseService.instance.getMenuPerformance();
        if (localData != null) {
          menuAnalysisResponse.value = MenuAnalysis.fromJson(localData);
          syncController.setStatus(SyncStatus.partiallySynced);
          isMenuLoading.value = false;
        }
      }

      if (syncController.isOnline) {
        syncController.setStatus(SyncStatus.syncing);
        final response = await apiService.getMenuPerformance(startDate: startDate, endDate: endDate, limit: limit);
        menuAnalysisResponse.value = response;
        if (startDate == null && endDate == null) {
          await LocalDatabaseService.instance.saveMenuPerformance(response.toJson());
        }
        syncController.setStatus(SyncStatus.synced);
      }
    } catch (e) {
      log("Error fetching menu performance: $e");
      syncController.setStatus(SyncStatus.offline);
    } finally {
      isMenuLoading.value = false;
    }
  }

  Future<void> fetchRevenueAnalytics({
    String? startDate,
    String? endDate,
    String groupBy = 'day',
  }) async {
    final syncController = Get.find<SyncController>();
    try {
      isRevenueLoading.value = true;
      if (startDate == null && endDate == null) {
        final localData = await LocalDatabaseService.instance.getRevenueAnalytics();
        if (localData != null) {
          revenueAnalyticsResponse.value = RevenueAnalytics.fromJson(localData);
          syncController.setStatus(SyncStatus.partiallySynced);
          isRevenueLoading.value = false;
        }
      }

      if (syncController.isOnline) {
        syncController.setStatus(SyncStatus.syncing);
        final response = await apiService.getRevenueAnalytics(startDate: startDate, endDate: endDate, groupBy: groupBy);
        revenueAnalyticsResponse.value = response;
        if (startDate == null && endDate == null) {
          await LocalDatabaseService.instance.saveRevenueAnalytics(response.toJson());
        }
        syncController.setStatus(SyncStatus.synced);
      }
    } catch (e) {
      log("Error fetching revenue analytics: $e");
      syncController.setStatus(SyncStatus.offline);
    } finally {
      isRevenueLoading.value = false;
    }
  }

  Future<void> fetchOrderAnalytics({
    String? startDate,
    String? endDate,
    String groupBy = 'day',
  }) async {
    final syncController = Get.find<SyncController>();
    try {
      isOrderLoading.value = true;
      if (startDate == null && endDate == null) {
        final localData = await LocalDatabaseService.instance.getOrderAnalytics();
        if (localData != null) {
          orderAnalyticsResponse.value = OrderAnalytics.fromJson(localData);
          syncController.setStatus(SyncStatus.partiallySynced);
          isOrderLoading.value = false;
        }
      }

      if (syncController.isOnline) {
        syncController.setStatus(SyncStatus.syncing);
        final response = await apiService.getOrderAnalytics(startDate: startDate, endDate: endDate, groupBy: groupBy);
        orderAnalyticsResponse.value = response;
        if (startDate == null && endDate == null) {
          await LocalDatabaseService.instance.saveOrderAnalytics(response.toJson());
        }
        syncController.setStatus(SyncStatus.synced);
      }
    } catch (e) {
      log("Error fetching order analytics: $e");
      syncController.setStatus(SyncStatus.offline);
    } finally {
      isOrderLoading.value = false;
    }
  }

  Future<void> fetchPaymentStats({
    String? startDate,
    String? endDate,
  }) async {
    final syncController = Get.find<SyncController>();
    try {
      isPaymentLoading.value = true;
      if (startDate == null && endDate == null) {
        final localData = await LocalDatabaseService.instance.getPaymentStats();
        if (localData != null) {
          paymentStatsResponse.value = PaymentStats.fromJson(localData);
          syncController.setStatus(SyncStatus.partiallySynced);
          isPaymentLoading.value = false;
        }
      }

      if (syncController.isOnline) {
        syncController.setStatus(SyncStatus.syncing);
        final response = await apiService.getPaymentStats(startDate: startDate, endDate: endDate);
        paymentStatsResponse.value = response;
        if (startDate == null && endDate == null) {
          await LocalDatabaseService.instance.savePaymentStats(response.toJson());
        }
        syncController.setStatus(SyncStatus.synced);
      }
    } catch (e) {
      log("Error fetching payment stats: $e");
      syncController.setStatus(SyncStatus.offline);
    } finally {
      isPaymentLoading.value = false;
    }
  }

  Future<void> fetchHourlyTrends({
    String? startDate,
    String? endDate,
  }) async {
    final syncController = Get.find<SyncController>();
    try {
      isHourlyLoading.value = true;
      if (startDate == null && endDate == null) {
        final localData = await LocalDatabaseService.instance.getHourlyTrends();
        if (localData != null) {
          hourlyTrendsResponse.value = HourlyTrends.fromJson(localData);
          syncController.setStatus(SyncStatus.partiallySynced);
          isHourlyLoading.value = false;
        }
      }

      if (syncController.isOnline) {
        syncController.setStatus(SyncStatus.syncing);
        final response = await apiService.getHourlyTrends(startDate: startDate, endDate: endDate);
        hourlyTrendsResponse.value = response;
        if (startDate == null && endDate == null) {
          await LocalDatabaseService.instance.saveHourlyTrends(response.toJson());
        }
        syncController.setStatus(SyncStatus.synced);
      }
    } catch (e) {
      log("Error fetching hourly trends: $e");
      syncController.setStatus(SyncStatus.offline);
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
