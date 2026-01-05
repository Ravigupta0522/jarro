import 'dart:developer' as dev;
import 'package:vfoods/core/helpers/exports.dart';
import 'package:vfoods/core/models/response_model/payments/get_payment_res.dart';
import 'package:vfoods/features/admin/invoice/controller/admin_invoice_controller.dart';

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

      dev.log("Payment submissions fetched: ${paymentsList.length}");
    } catch (e, stackTrace) {
      loading(false);
      ErrorHandler.handleError(e, stackTrace: stackTrace);
    }
  }

  void onPageChanged(int page) {
    currentPage(page);
    getPaymentSubmissions();
  }

  Future<void> approvePayment(PaymentSubmission submission) async {
    try {
      loading(true);

      dev.log("🔵 Approving payment for submission ID: ${submission.id}");

      // Approve payment via API
      var res = await apiService.approvePayment(submission.id!, {});

      dev.log(
          "🔵 Payment approval response - Success: ${res.success}, Invoice ID: ${res.data?.invoiceId}");

      if (res.success == true) {
        Helpers.showSnackBar(res.message ?? "Payment approved successfully");

        // Fetch the order associated with this payment to generate invoice
        if (submission.tableId?.id != null) {
          dev.log("🟢 Fetching order for table: ${submission.tableId!.id}");

          try {
            // Fetch orders for this user (by mobile number)
            final ordersRes = await apiService.getAdminOrders(
              search: submission.user?.mobile,
              page: 1,
              limit: 10,
            );

            dev.log(
                "🟢 Orders fetch response - Total orders: ${ordersRes.data?.length}");

            if (ordersRes.data != null && ordersRes.data!.isNotEmpty) {
              // Find the order that matches this payment (most recent order for this table)
              final order = ordersRes.data!.first;

              dev.log("🟢 Found order: ${order.id}, generating invoice...");

              // Initialize AdminInvoiceController with the order
              final invoiceController = Get.put(AdminInvoiceController());
              invoiceController.order = order;
              invoiceController.hasInvoice.value = false;
              invoiceController.initControllers();

              // Refresh payments list before navigating
              await getPaymentSubmissions(isRefresh: true);

              // Directly generate invoice (same as orders flow)
              // This will navigate to invoice preview screen
              await invoiceController.handleCreateInvoice();

              dev.log("🟢 Invoice generated and navigated to preview");
            } else {
              dev.log("🔴 No orders found for this user");
              Helpers.showSnackBar(
                  "Payment approved but order not found. Please create invoice manually.");
              await getPaymentSubmissions(isRefresh: true);
            }
          } catch (e) {
            dev.log("🔴 Error generating invoice: $e");
            Helpers.showSnackBar(
                "Payment approved but couldn't generate invoice. Please create manually.");
            await getPaymentSubmissions(isRefresh: true);
          }
        } else {
          dev.log("🔴 No table ID in payment submission");
          Helpers.showSnackBar(
              "Payment approved but table ID not found. Please create invoice manually.");
          await getPaymentSubmissions(isRefresh: true);
        }
      } else {
        dev.log("🔴 Payment approval failed: ${res.message}");
        Helpers.showSnackBar(res.message ?? "Failed to approve payment");
      }
    } catch (e, stackTrace) {
      dev.log("🔴 Exception in approvePayment: $e");
      ErrorHandler.handleError(e, stackTrace: stackTrace);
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
    } catch (e, stackTrace) {
      ErrorHandler.handleError(e, stackTrace: stackTrace);
    } finally {
      loading(false);
    }
  }
}
