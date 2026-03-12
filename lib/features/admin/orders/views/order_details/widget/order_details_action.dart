import 'package:vfoods/features/admin/invoice/controller/admin_invoice_controller.dart';
import 'package:vfoods/features/admin/invoice/views/create_invoice.dart';
import 'package:vfoods/features/admin/invoice/views/invoice_preview_screen.dart';
import 'package:vfoods/features/admin/orders/controller/admin_order_controller.dart';
import 'package:vfoods/core/models/request_model/invoice/create_invoice_req.dart'
    as req;
import 'dart:math';

import '../../../../../../core/helpers/exports.dart';
import '../../../../../../core/models/response_model/admin_order/create_invoice_response.dart';

Widget invoiceActionButtons(
  AdminOrderController controller,
) {
  return Obx(() {
    final order = controller.selectedOrder.value;
    final hasInvoice = order?.invoiceId?.isNotEmpty ?? false;

    // If invoice exists, show only Invoice Preview button
    if (hasInvoice) {
      return Center(
        child: SizedBox(
          width: Helpers.isMobile ? double.infinity : 300,
          child: PrimaryButton(
            onPressed: () async {
              if (order == null) return;

              try {
                // Show loading
                Get.dialog(
                  const Center(child: CircularProgressIndicator()),
                  barrierDismissible: false,
                );

                final orderIdToCheck = order.parentOrderId ?? order.id;

                final response = await controller.apiService.getInvoices(
                  userName: order.user?.name,
                  userMobile: order.user?.mobile,
                  page: 1,
                  limit: 10,
                );

                Get.back();

                if (response.data != null && response.data!.isNotEmpty) {
                  final matchingInvoice = response.data!.firstWhere(
                    (invoice) => invoice.parentOrderId == orderIdToCheck,
                    orElse: () => response.data!.first,
                  );

                  if (matchingInvoice.parentOrderId == orderIdToCheck) {
                    final invoice = Invoice.fromJson(matchingInvoice.toJson());

                    final invoiceResponse = CreateInvoicesResponse(
                      message: AppStrings.invoiceFetchedSuccess.tr,
                      invoice: invoice,
                    );

                    // Update controller so Order Details screen also shows full info
                    controller.selectedOrderInvoice.value = invoice;

                    Get.to(
                      () => AdminInvoicePreviewScreen(
                        invoiceResponse: invoiceResponse,
                      ),
                      binding:
                          BindingsBuilder.put(() => AdminInvoiceController()),
                    );
                  } else {
                    Helpers.showSnackBar(AppStrings.invoiceNotFound.tr);
                  }
                } else {
                  Helpers.showSnackBar(AppStrings.invoiceNotFound.tr);
                }
              } catch (e, stackTrace) {
                Get.back(); // Close loading
                ErrorHandler.handleError(e, stackTrace: stackTrace);
              }
            },
            text: AppStrings.invoicePreview.tr,
            backgroundColor: AppColors.green,
          ),
        ),
      );
    }

    // Show 2 buttons if no invoice exists
    return Row(
      children: [
        Expanded(
          child: OutlinedPrimaryButton(
            onPressed: () {
              if (order != null) {
                Get.to(
                  () => const CreateInvoiceScreen(),
                  binding: BindingsBuilder.put(() => AdminInvoiceController()),
                  arguments: order,
                );
              }
            },
            text: AppStrings.createInvoice.tr,
          ),
        ),
        horizontalSpace16,
        Expanded(
          child: PrimaryButton(
            onPressed: () async {
              if (order == null) return;

              try {
                // Show loading
                Get.dialog(
                  const Center(child: CircularProgressIndicator()),
                  barrierDismissible: false,
                );

                final invCtrl = Get.put(AdminInvoiceController());
                // Populate controller with order data (same as CreateInvoiceScreen)
                invCtrl.order = order;
                invCtrl.initControllers();

                // Prepare request
                final payment = req.Payment(
                  method: invCtrl.selectedPaymentMethod.value.toLowerCase(),
                  transactionId:
                      'TXN${DateTime.now().millisecondsSinceEpoch}${Random().nextInt(999)}',
                );

                final request = req.CreateInvoicesRequest(
                    parentOrderId: order.parentOrderId ?? order.id,
                    tableId: order.tableId?.id ?? order.tableId?.tableNumber,
                    user: req.User(
                      name: invCtrl.userNameCtrl.text,
                      mobile: invCtrl.userMobileCtrl.text,
                    ),
                    payment: payment,
                    discount:
                        double.tryParse(invCtrl.discountCtrl.text) ?? 0.0);

                // Call API
                final response =
                    await invCtrl.apiService.createInvoice(request);

                // Close loading
                if (Get.isDialogOpen == true) Get.back();

                if (response.invoice?.id != null) {
                  order.invoiceId = response.invoice!.id;
                  controller.selectedOrderInvoice.value =
                      response.invoice; // Update UI with full invoice
                  controller.selectedOrder.refresh(); // Update UI

                  // Add delay to ensure backend has processed all related invoices
                  await Future.delayed(const Duration(milliseconds: 500));
                  controller.fetchOrders(
                      showLoading: false); // Refresh all orders

                  Helpers.showSnackBar(AppStrings.invoiceCreatedSuccess.tr);

                  // Navigate to preview
                  Get.to(
                    () => AdminInvoicePreviewScreen(
                      invoiceResponse: response,
                    ),
                    binding:
                        BindingsBuilder.put(() => AdminInvoiceController()),
                  );
                } else {
                  Helpers.showSnackBar(AppStrings.invoiceGenerationFailed.tr);
                }
              } catch (e, stackTrace) {
                if (Get.isDialogOpen == true) Get.back();
                ErrorHandler.handleError(e, stackTrace: stackTrace);
              }
            },
            text: AppStrings.generateShare.tr,
            backgroundColor: AppColors.green,
          ),
        ),
      ],
    );
  });
}
