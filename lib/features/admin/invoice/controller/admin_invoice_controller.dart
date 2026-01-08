import 'dart:async';
import 'dart:math';
import 'package:vfoods/core/helpers/exports.dart';
import 'package:vfoods/core/models/request_model/invoice/create_invoice_req.dart'
    as req;
import 'package:vfoods/core/models/response_model/admin_order/admin_order_response.dart';
import 'package:vfoods/core/models/response_model/admin_order/create_invoice_response.dart'
    as res;
import 'package:vfoods/features/admin/invoice/views/invoice_preview_screen.dart';
import 'package:vfoods/features/admin/invoice/utils/common_invoice_pdf_utils.dart';
import 'package:vfoods/features/admin/orders/admin_order_controller.dart';
import 'dart:ui' as ui;
import 'package:flutter/rendering.dart';
import 'package:dio/dio.dart' as dio;
import 'package:printing/printing.dart';
import 'package:vfoods/core/services/web_share_service.dart';
import 'package:flutter/foundation.dart';
import 'package:vfoods/features/admin/invoice/utils/invoice_pdf_helper.dart';

class AdminInvoiceController extends GetxController {
  final apiService = DioClient().apiService;

  final userNameCtrl = TextEditingController();
  final userMobileCtrl = TextEditingController();
  final List<TextEditingController> itemNameCtrls = [];
  final List<TextEditingController> itemQtyCtrls = [];
  final List<TextEditingController> itemPriceCtrls = [];
  final List<TextEditingController> itemTotalCtrls = [];

  // Charge controllers
  final serviceChargeCtrl = TextEditingController();
  final tableChargeCtrl = TextEditingController();
  final discountCtrl = TextEditingController();
  RxList<res.CreateInvoicesResponse> invoices =
      <res.CreateInvoicesResponse>[].obs;

  RxString selectedPaymentMethod = 'Cash'.obs;
  RxBool loading = false.obs;
  RxBool hasInvoice = false.obs;
  RxInt refreshTrigger = 0.obs;

  // WhatsApp Cooldown
  RxBool isWhatsAppCooldown = false.obs;
  RxInt whatsappCooldownSeconds = 0.obs;
  Timer? _cooldownTimer;

  AdminOrder? order;

  @override
  void onInit() {
    super.onInit();
    // Handle both cases: invoice creation from order and invoice preview from manual billing
    if (Get.arguments != null && Get.arguments is AdminOrder) {
      order = Get.arguments as AdminOrder;
      hasInvoice.value =
          order!.invoiceId != null && order!.invoiceId!.isNotEmpty;
      initControllers();
    }
  }

  @override
  void onClose() {
    userNameCtrl.dispose();
    userMobileCtrl.dispose();
    serviceChargeCtrl.dispose();
    tableChargeCtrl.dispose();
    discountCtrl.dispose();
    for (final c in [
      ...itemNameCtrls,
      ...itemQtyCtrls,
      ...itemPriceCtrls,
      ...itemTotalCtrls,
    ]) {
      c.dispose();
    }
    _cooldownTimer?.cancel();
    super.onClose();
  }

  // -------------------- Init --------------------
  void initControllers() {
    if (order == null) return;

    userNameCtrl.text = order?.user?.name ?? '';
    userMobileCtrl.text = order?.user?.mobile ?? '';

    order?.items?.forEach((i) {
      final qty = i.quantity ?? 1;
      final price = i.priceAtOrderTime ?? 0;
      final total = qty * price;

      // Use menuItemId.name if available, otherwise use direct name field
      final itemName = i.menuItemId?.name ?? i.name ?? '';
      itemNameCtrls.add(TextEditingController(text: itemName));
      itemQtyCtrls.add(TextEditingController(text: qty.toString()));
      itemPriceCtrls.add(TextEditingController(text: price.toString()));
      itemTotalCtrls.add(TextEditingController(text: total.toString()));
    });

    // Initialize charge controllers from appliedCharges
    double serviceCharge = 0;
    double tableCharge = 0;

    if (order?.charges?.appliedCharges != null) {
      for (var charge in order!.charges!.appliedCharges!) {
        if (charge.name?.toLowerCase().contains('service') ?? false) {
          serviceCharge = charge.amount ?? 0;
        } else if (charge.name?.toLowerCase().contains('table') ?? false) {
          tableCharge = charge.amount ?? 0;
        }
      }
    }

    serviceChargeCtrl.text = serviceCharge.toString();
    tableChargeCtrl.text = tableCharge.toString();
    discountCtrl.text = (order?.charges?.discount ?? 0).toString();

    updateCharges();
  }

  // -------------------- Calculations --------------------
  void updateItemTotal(int index) {
    final qty = double.tryParse(itemQtyCtrls[index].text) ?? 0;
    final price = double.tryParse(itemPriceCtrls[index].text) ?? 0;

    itemTotalCtrls[index].text = (qty * price).toStringAsFixed(2);
    updateCharges();
  }

  void updateCharges() {
    // Trigger UI refresh when discount or any charge is updated
    refreshTrigger.value++;
  }

  // -------------------- Create Invoice --------------------
  Future<void> handleCreateInvoice() async {
    if (order == null) {
      Helpers.showSnackBar("Order not found");
      return;
    }

    try {
      loading(true);

      final payment = req.Payment(
        method: selectedPaymentMethod.value.toLowerCase(),
        transactionId: _generateTxnId(),
      );

      final request = req.CreateInvoicesRequest(
          parentOrderId: order!.id,
          tableId: order!.tableId?.id ?? order!.tableId?.tableNumber,
          user: req.User(
            name: userNameCtrl.text,
            mobile: userMobileCtrl.text,
          ),
          payment: payment,
          discount: double.tryParse(discountCtrl.text) ?? 0.0);

      final response = await apiService.createInvoice(request);
      invoices.add(response);

      if (response.invoice?.id != null) {
        hasInvoice(true);
        order!.invoiceId = response.invoice!.id;
      }

      Helpers.showSnackBar("Invoice created successfully ✅");

      // Refresh orders list to get updated status from backend
      await _refreshOrders();

      Get.off(
        () => AdminInvoicePreviewScreen(invoiceResponse: response),
        binding: BindingsBuilder.put(() => AdminInvoiceController()),
      );
    } catch (e, stackTrace) {
      ErrorHandler.handleError(e, stackTrace: stackTrace);
    } finally {
      loading(false);
    }
  }

  // -------------------- PDF --------------------
  Future<Uint8List> generatePdf(
      res.CreateInvoicesResponse invoiceResponse) async {
    final invoice = invoiceResponse.invoice;
    if (invoice == null) return Uint8List(0);

    final auth = Get.find<AuthController>();

    return generateCommonInvoicePdf(
      restaurantName: auth.user.value?.username ?? '',
      restaurantAddress: '',
      invoiceId: invoice.id ?? '',
      customerName: invoice.user?.name ?? '',
      customerMobile: invoice.user?.mobile ?? '',
      invoiceDate: DateTime.now(),
      items: invoice.items
              ?.map((e) => {
                    'name': e.name,
                    'quantity': e.quantity,
                    'price': e.priceAtOrderTime,
                    'total': e.total,
                  })
              .toList() ??
          [],
      charges: {
        'subTotal': invoice.charges?.subTotal,
        'appliedCharges': invoice.charges?.appliedCharges
            ?.map((c) => {
                  'name': c.name,
                  'type': c.type,
                  'value': c.value,
                  'amount': c.amount,
                })
            .toList(),
        'discount': invoice.charges?.discount,
        'grandTotal': invoice.charges?.grandTotal,
      },
      payment: {
        'method': invoice.payment?.method,
        'status': invoice.payment?.status,
      },
    );
  }

  // -------------------- Helpers --------------------
  String formatAmount(num? value) =>
      value == null ? '0.00' : value.toStringAsFixed(2);

  String _generateTxnId() =>
      'TXN${DateTime.now().millisecondsSinceEpoch}${Random().nextInt(999)}';

  Future<void> _refreshOrders() async {
    try {
      final ctrl = Get.find<AdminOrderController>();
      await ctrl.fetchOrders();
    } catch (_) {}
  }

  // -------------------- WhatsApp Invoice --------------------

  /// Capture invoice widget as image
  Future<Uint8List?> captureInvoiceAsImage(GlobalKey invoiceKey) async {
    try {
      // Show loading dialog
      Get.dialog(
        const Center(
          child: Card(
            child: Padding(
              padding: EdgeInsets.all(24.0),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  CircularProgressIndicator(),
                  SizedBox(height: 16),
                  Text('Preparing invoice...'),
                ],
              ),
            ),
          ),
        ),
        barrierDismissible: false,
      );

      // Wait a bit for the widget to render
      await Future.delayed(const Duration(milliseconds: 500));

      // Find the RenderRepaintBoundary
      final boundary = invoiceKey.currentContext?.findRenderObject()
          as RenderRepaintBoundary?;

      if (boundary == null) {
        throw Exception('Could not capture invoice');
      }

      // Capture the image
      final image = await boundary.toImage(pixelRatio: 3.0);
      final byteData = await image.toByteData(format: ui.ImageByteFormat.png);

      // Close loading dialog
      Get.back();

      if (byteData == null) {
        throw Exception('Failed to convert image to bytes');
      }

      return byteData.buffer.asUint8List();
    } catch (e) {
      // Close loading dialog if open
      if (Get.isDialogOpen ?? false) {
        Get.back();
      }
      Helpers.showSnackBar('Failed to capture invoice: $e');
      return null;
    }
  }

  /// Send invoice via WhatsApp
  Future<void> sendInvoiceViaWhatsApp(
    res.Invoice? invoice,
    GlobalKey invoiceKey,
  ) async {
    if (invoice == null) {
      Helpers.showSnackBar('No invoice data available');
      return;
    }

    if (isWhatsAppCooldown.value) {
      Helpers.showSnackBar(
          'Please wait ${whatsappCooldownSeconds.value} seconds before sending again');
      return;
    }

    try {
      // Capture invoice as image
      final imageBytes = await captureInvoiceAsImage(invoiceKey);
      if (imageBytes == null) return;

      // Show sending dialog
      Get.dialog(
        const Center(
          child: Card(
            child: Padding(
              padding: EdgeInsets.all(24.0),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  CircularProgressIndicator(),
                  SizedBox(height: 16),
                  Text('Sending invoice via WhatsApp...'),
                ],
              ),
            ),
          ),
        ),
        barrierDismissible: false,
      );

      // Prepare multipart file
      final multipartFile = dio.MultipartFile.fromBytes(
        imageBytes,
        filename: 'invoice_${invoice.id}.png',
        contentType: MediaType('image', 'png'),
      );

      // Call API
      // Format mobile number: Add +91 if length is 10
      String mobile = invoice.user?.mobile ?? '';
      if (mobile.length == 10) {
        mobile = '+91$mobile';
      }

      // Use order number from order object if available, otherwise use invoice ID
      String orderNo = order?.orderNumber ?? invoice.id ?? '';

      // Call API
      final response = await apiService.sendInvoiceOnWhatsapp(
        mobile,
        invoice.user?.name ?? 'Customer',
        orderNo,
        invoice.charges?.grandTotal?.toStringAsFixed(2) ?? '0.00',
        [multipartFile],
      );

      // Close loading dialog
      Get.back();

      if (response.success == true) {
        Helpers.showSnackBar(
          response.message ?? 'Invoice sent successfully via WhatsApp',
        );
        _startWhatsAppCooldown();
      } else {
        Helpers.showSnackBar(
          response.message ?? 'Failed to send invoice',
        );
      }
    } catch (e) {
      // Close loading dialog if open
      if (Get.isDialogOpen ?? false) {
        Get.back();
      }
      Helpers.showSnackBar('Error sending invoice: $e');
      debugPrint('WhatsApp send error: $e');
    }
  }

  void resetForm() {
    userNameCtrl.clear();
    userMobileCtrl.clear();
    itemNameCtrls.clear();
    itemQtyCtrls.clear();
    itemPriceCtrls.clear();
    itemTotalCtrls.clear();
    selectedPaymentMethod('Cash');
  }

  void _startWhatsAppCooldown() {
    isWhatsAppCooldown.value = true;
    whatsappCooldownSeconds.value = 300; // 5 minutes
    _cooldownTimer?.cancel();
    _cooldownTimer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (whatsappCooldownSeconds.value > 0) {
        whatsappCooldownSeconds.value--;
      } else {
        isWhatsAppCooldown.value = false;
        timer.cancel();
      }
    });
  }

  // -------------------- Invoice Actions (Print, Share, Download) --------------------

  Future<Uint8List?> _generatePdfWithLoading(res.Invoice? invoice) async {
    try {
      // Show loading dialog
      Get.dialog(
        const Center(
          child: Card(
            child: Padding(
              padding: EdgeInsets.all(24.0),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  CircularProgressIndicator(),
                  SizedBox(height: 16),
                  Text('Generating PDF...'),
                ],
              ),
            ),
          ),
        ),
        barrierDismissible: false,
      );

      // Generate PDF
      final pdfData = await InvoicePdfHelper.generatePdf(invoice);

      // Close loading dialog
      Get.back();

      return pdfData;
    } catch (e) {
      // Close loading dialog if open
      if (Get.isDialogOpen ?? false) {
        Get.back();
      }
      Helpers.showSnackBar('Failed to generate PDF: $e');
      return null;
    }
  }

  Future<void> printInvoice(res.Invoice? invoice) async {
    final pdfData = await _generatePdfWithLoading(invoice);
    if (pdfData != null) {
      await Printing.layoutPdf(
        onLayout: (format) async => pdfData,
      );
    }
  }

  Future<void> shareInvoice(res.Invoice? invoice) async {
    final pdfData = await _generatePdfWithLoading(invoice);
    if (pdfData != null) {
      final filename = 'invoice_${invoice?.id}.pdf';

      // Use Web Share API on web platform
      if (kIsWeb) {
        final success = await WebShareService.sharePdf(
          bytes: pdfData,
          filename: filename,
        );
        if (!success) {
          Helpers.showSnackBar('Failed to share invoice');
        }
      } else {
        // Use printing package on mobile/desktop apps
        await Printing.sharePdf(
          bytes: pdfData,
          filename: filename,
        );
      }
    }
  }

  Future<void> downloadInvoice(res.Invoice? invoice) async {
    final pdfData = await _generatePdfWithLoading(invoice);
    if (pdfData != null) {
      final filename = 'invoice_${invoice?.id}.pdf';

      if (kIsWeb) {
        // Show loading while download happens
        Get.dialog(
          const Center(
            child: Card(
              child: Padding(
                padding: EdgeInsets.all(24.0),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    CircularProgressIndicator(),
                    SizedBox(height: 16),
                    Text('Downloading...'),
                  ],
                ),
              ),
            ),
          ),
          barrierDismissible: false,
        );

        await Future.delayed(const Duration(milliseconds: 300));

        WebShareService.downloadPdf(
          bytes: pdfData,
          filename: filename,
        );

        Get.back();
      } else {
        // Use printing package on mobile/desktop apps
        await Printing.sharePdf(
          bytes: pdfData,
          filename: filename,
        );
      }
      if (!Helpers.isMobile) {
        Helpers.showSnackBar('Invoice downloaded');
      }
    }
  }
}
