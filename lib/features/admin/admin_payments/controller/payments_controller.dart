import 'dart:developer' as dev;
import 'package:vfoods/core/helpers/exports.dart';
import 'package:vfoods/core/models/response_model/admin_order/create_invoice_response.dart';
import 'package:vfoods/core/models/response_model/payments/get_payment_res.dart';
import 'package:vfoods/features/admin/invoice/invoice_preview_screen.dart';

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
    } catch (e) {
      loading(false);
      ErrorHandler.handleError(e);
    }
  }

  void onPageChanged(int page) {
    currentPage(page);
    getPaymentSubmissions();
  }

  Future<void> approvePayment(PaymentSubmission submission) async {
    try {
      loading(true);

      // Approve payment via API - backend will auto-generate invoice and update order status to completed
      var res = await apiService.approvePayment(submission.id!, {});

      if (res.success == true) {
        Helpers.showSnackBar(
            res.message ?? "Payment approved and order completed");

        // If backend returned invoice ID, fetch and show invoice
        if (res.data?.invoiceId != null) {
          try {
            // Fetch the generated invoice details
            final invoiceRes = await apiService.getInvoices(
              userName: submission.user?.name,
              userMobile: submission.user?.mobile,
              page: 1,
              limit: 1,
            );

            if (invoiceRes.data != null && invoiceRes.data!.isNotEmpty) {
              // Find the invoice that matches the returned invoice ID
              final datumInvoice = invoiceRes.data!.firstWhere(
                (inv) => inv.id == res.data!.invoiceId,
                orElse: () => invoiceRes.data!.first,
              );

              // Convert Datum to Invoice
              final invoice = Invoice(
                id: datumInvoice.id,
                parentOrderId: datumInvoice.parentOrderId,
                restaurantId: datumInvoice.restaurantId,
                tableId: datumInvoice.tableId,
                user: datumInvoice.user != null
                    ? User(
                        name: datumInvoice.user!.name,
                        mobile: datumInvoice.user!.mobile,
                      )
                    : null,
                items: datumInvoice.items
                    ?.map((item) => Item(
                          orderId: item.orderId,
                          menuItemId: item.menuItemId,
                          name: item.name,
                          variantLabel: item.variantLabel,
                          quantity: item.quantity,
                          priceAtOrderTime: item.priceAtOrderTime,
                          total: item.total,
                        ))
                    .toList(),
                charges: datumInvoice.charges != null
                    ? Charges(
                        subTotal: datumInvoice.charges!.subTotal,
                        taxes: datumInvoice.charges!.taxes
                            ?.map((tax) => Tax(
                                  name: tax.name,
                                  percentage: tax.percentage,
                                  amount: tax.amount,
                                  id: tax.id,
                                ))
                            .toList(),
                        serviceCharge: datumInvoice.charges!.serviceCharge,
                        tableCharge: datumInvoice.charges!.tableCharge,
                        discount: datumInvoice.charges!.discount,
                        grandTotal: datumInvoice.charges!.grandTotal,
                      )
                    : null,
                payment: datumInvoice.payment != null
                    ? Payment(
                        method: datumInvoice.payment!.method,
                        status: datumInvoice.payment!.status,
                        transactionId: datumInvoice.payment!.transactionId,
                        paidAmount: datumInvoice.payment!.paidAmount?.toInt(),
                        paidAt: datumInvoice.payment!.paidAt,
                      )
                    : null,
                createdAt: datumInvoice.createdAt,
                updatedAt: datumInvoice.updatedAt,
                v: datumInvoice.v,
              );

              // Navigate to invoice preview
              Get.to(() => AdminInvoicePreviewScreen(
                    invoiceResponse: CreateInvoicesResponse(
                      message: "Invoice generated",
                      invoice: invoice,
                    ),
                  ));
            }
          } catch (e) {
            dev.log("Error fetching invoice: $e");
            Helpers.showSnackBar(
                "Payment approved but couldn't load invoice. Check invoices section.");
          }
        }

        await getPaymentSubmissions(isRefresh: true);
      } else {
        Helpers.showSnackBar(res.message ?? "Failed to approve payment");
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
