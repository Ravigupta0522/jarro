import 'dart:developer';
import 'package:intl/intl.dart';
import 'package:vfoods/core/helpers/exports.dart';
import 'package:vfoods/core/models/response_model/admin_analytics/analytics_dashboard_res.dart';
import 'package:vfoods/core/models/response_model/admin_order/get_invoice_res.dart';

class AnalyticsController extends GetxController {
  final apiService = DioClient().apiService;
  final RxBool isLoading = false.obs;
  Rx<GetInvoicesResponce?> invoicesResponse = Rx<GetInvoicesResponce?>(null);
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

  final Map<String, num> itemFrequency = {};
  @override
  void onInit() {
    super.onInit();
    fetchInvoice();
    fetchDashboard(
      startDate:
          DateFormat('yyyy-MM-dd').format(selectedDateRange.value!.start),
      endDate: DateFormat('yyyy-MM-dd').format(selectedDateRange.value!.end),
    );
  }

  Future<void> fetchInvoice({
    String? userName,
    String? userMobile,
    int page = 1,
    int limit = 10,
  }) async {
    try {
      isLoading.value = true;

      final response = await apiService.getInvoices(
        userName: userName,
        userMobile: userMobile,
        page: page,
        limit: limit,
      );
      invoicesResponse.value = response;
      log("Fetched invoices item: ${response.data?.first.items?.length}");
    } catch (e) {
      Get.snackbar("Error", e.toString());
    } finally {
      isLoading.value = false;
    }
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

extension PopularItems on AnalyticsController {
  List<Map<String, dynamic>> getMostOrderedItems({int top = 5}) {
    final invoices = invoicesResponse.value?.data ?? [];
    final Map<String, num> itemFrequency = {};

    for (var invoice in invoices) {
      for (var item in invoice.items ?? []) {
        if (item.name == null) continue;

        final quantity = item.quantity ?? 1;
        itemFrequency[item.name!] = (itemFrequency[item.name!] ?? 0) + quantity;
      }
    }

    final List<Map<String, dynamic>> sortedItems = itemFrequency.entries
        .map((e) => {"name": e.key, "orders": e.value})
        .toList();

    sortedItems.sort((a, b) => b["orders"].compareTo(a["orders"]));
    return sortedItems.take(top).toList();
  }
}
