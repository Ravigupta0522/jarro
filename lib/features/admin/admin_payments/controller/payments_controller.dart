import 'dart:developer';
import 'package:vfoods/core/helpers/exports.dart';
import 'package:vfoods/core/models/response_model/payments/get_payment_res.dart';

class AdminPaymentsController extends GetxController {
  final apiService = DioClient().apiService;

  RxList<PaymentSubmission> paymentsList = RxList<PaymentSubmission>();

  RxBool loading = true.obs;

  RxInt totalItem = 0.obs,
      totalPage = 0.obs,
      currentPage = 1.obs,
      limit = 10.obs;
  // Selected status filter
  final Rxn<PaymentStatus> selectedStatus = Rxn<PaymentStatus>();

  @override
  void onReady() {
    super.onReady();
    getPaymentSubmissions();
  }

  /// ----------------- Filter Methods -----------------

  void filterByStatus(PaymentStatus? status) {
    selectedStatus(status);
    currentPage(1); // Reset to first page when filtering
    getPaymentSubmissions();
  }

  void clearFilter() {
    selectedStatus(null);
    currentPage(1);
    getPaymentSubmissions();
  }

  /// ----------------- API Calls -----------------

  Future<void> getPaymentSubmissions() async {
    try {
      loading(true);

      var res = await apiService.getPaymentSubmissions(
        page: currentPage(),
        limit: limit(),
        status: selectedStatus()?.value,
      );

      if (res.data != null) {
        paymentsList(res.data!.submissions ?? []);
        totalItem(res.data!.pagination?.totalCount ?? 0);
        totalPage(res.data!.pagination?.totalPages ?? 0);
        currentPage(res.data!.pagination?.page ?? 1);
        limit(res.data!.pagination?.limit ?? 10);
      } else {
        paymentsList([]);
        totalItem(0);
        totalPage(0);
      }

      loading(false);

      log("Payment submissions fetched: ${paymentsList.length}");
    } catch (e) {
      loading(false);
      ErrorHandler.handleError(e);
    }
  }

  void onPageChanged(int page) {
    currentPage(page);
    getPaymentSubmissions();
  }
}
