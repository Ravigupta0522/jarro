import 'dart:developer';

import 'package:vfoods/core/helpers/exports.dart';
import 'package:vfoods/core/models/response_model/admin_order/get_invoice_res.dart';

class AnalyticsController extends GetxController {
  final apiService = DioClient().apiService;
  final RxBool isLoading = false.obs;
  Rx<GetInvoicesResponce?> invoicesResponse = Rx<GetInvoicesResponce?>(null);
  RxInt totalItem = 0.obs,
      totalPage = 0.obs,
      currentPage = 1.obs,
      limit = 20.obs;

  @override
  void onInit() {
    super.onInit();
    fetchInvoice();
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
}
