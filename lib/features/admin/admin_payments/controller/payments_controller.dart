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
  // Selected status filter
  final Rxn<PaymentStatus> selectedStatus =
      Rxn<PaymentStatus>(PaymentStatus.pending);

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

  Future<void> getPaymentSubmissions({bool isRefresh = false}) async {
    try {
      if (!isRefresh) loading(true);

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

  Future<void> approvePayment(String id) async {
    try {
      loading(true);
      var res = await apiService.approvePayment(id, {});

      if (res.success == true) {
        Helpers.showSnackBar(
          res.message ?? "Payment approved successfully",
        );
        await getPaymentSubmissions(isRefresh: true);
      } else {
        Helpers.showSnackBar(
          res.message ?? "Failed to approve payment",
        );
      }
    } catch (e) {
      ErrorHandler.handleError(e);
    } finally {
      loading(false);
    }
  }

  Future<void> rejectPayment(String id, String reason) async {
    try {
      loading(true);

      var res = await apiService.rejectPayment(
        id,
        {"rejectionReason": reason},
      );

      if (res.success == true) {
        Helpers.showSnackBar(
          res.message ?? "Payment rejected successfully",
        );
        await getPaymentSubmissions(isRefresh: true);
      } else {
        Helpers.showSnackBar(
          res.message ?? "Failed to reject payment",
        );
      }
    } catch (e) {
      ErrorHandler.handleError(e);
    } finally {
      loading(false);
    }
  }
}
