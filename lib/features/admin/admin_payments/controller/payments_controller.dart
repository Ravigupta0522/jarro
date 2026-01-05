import 'package:vfoods/core/helpers/exports.dart';
import 'package:vfoods/core/models/response_model/payments/get_payment_res.dart';
import 'package:vfoods/features/admin/invoice/controller/admin_invoice_controller.dart';

class AdminPaymentsController extends GetxController {
  final apiService = DioClient().apiService;

  /// ---------------- STATE ----------------

  final RxList<PaymentSubmission> paymentsList = <PaymentSubmission>[].obs;

  final RxBool loading = false.obs;

  final RxInt totalItem = 0.obs;
  final RxInt totalPage = 0.obs;
  final RxInt currentPage = 1.obs;
  final RxInt limit = 10.obs;

  /// Selected status filter (default: pending)
  final Rxn<PaymentStatus> selectedStatus =
      Rxn<PaymentStatus>(PaymentStatus.pending);

  /// ---------------- LIFE CYCLE ----------------

  @override
  void onReady() {
    super.onReady();
    getPaymentSubmissions();
  }

  /// ---------------- FILTER METHODS ----------------

  void filterByStatus(PaymentStatus? status) {
    selectedStatus(status);
    currentPage(1);
    getPaymentSubmissions();
  }

  void clearFilter() {
    selectedStatus(null);
    currentPage(1);
    getPaymentSubmissions();
  }

  /// ---------------- API CALLS ----------------

  Future<void> getPaymentSubmissions({bool isRefresh = false}) async {
    try {
      if (!isRefresh) loading(true);

      final res = await apiService.getPaymentSubmissions(
        page: currentPage.value,
        limit: limit.value,
        status: selectedStatus()?.value,
      );

      if (res.data != null) {
        paymentsList.assignAll(res.data!.submissions ?? []);
        totalItem(res.data!.pagination?.totalCount ?? 0);
        totalPage(res.data!.pagination?.totalPages ?? 0);
        currentPage(res.data!.pagination?.page ?? 1);
        limit(res.data!.pagination?.limit ?? 10);
      } else {
        paymentsList.clear();
        totalItem(0);
        totalPage(0);
      }
    } catch (e, stackTrace) {
      ErrorHandler.handleError(e, stackTrace: stackTrace);
    } finally {
      loading(false);
    }
  }

  void onPageChanged(int page) {
    if (page == currentPage.value) return;
    currentPage(page);
    getPaymentSubmissions();
  }

  /// ---------------- APPROVE PAYMENT ----------------

  Future<void> approvePayment(PaymentSubmission submission) async {
    try {
      loading(true);

      final res = await apiService.approvePayment(
        submission.id!,
        {},
      );

      if (res.success == true) {
        await _handleInvoiceGeneration(submission);
      }
    } catch (e, stackTrace) {
      ErrorHandler.handleError(e, stackTrace: stackTrace);
    } finally {
      loading(false);
    }
  }

  Future<void> _handleInvoiceGeneration(PaymentSubmission submission) async {
    try {
      if (submission.tableId?.id == null) {
        await getPaymentSubmissions(isRefresh: true);
        return;
      }

      final ordersRes = await apiService.getAdminOrders(
        search: submission.user?.mobile,
        page: 1,
        limit: 10,
      );

      if (ordersRes.data == null || ordersRes.data!.isEmpty) {
        await getPaymentSubmissions(isRefresh: true);
        return;
      }

      final order = ordersRes.data!.first;

      final invoiceController = Get.put(AdminInvoiceController());
      invoiceController.order = order;
      invoiceController.hasInvoice.value = false;
      invoiceController.initControllers();

      await invoiceController.handleCreateInvoice();
      await getPaymentSubmissions(isRefresh: true);
    } catch (_) {
      await getPaymentSubmissions(isRefresh: true);
    }
  }

  /// ---------------- REJECT PAYMENT ----------------

  Future<void> rejectPayment(String id, String reason) async {
    try {
      loading(true);

      final res = await apiService.rejectPayment(
        id,
        {"rejectionReason": reason},
      );

      if (res.success == true) {
        await getPaymentSubmissions(isRefresh: true);
      }
    } catch (e, stackTrace) {
      ErrorHandler.handleError(e, stackTrace: stackTrace);
    } finally {
      loading(false);
    }
  }
}
