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
import 'package:vfoods/features/admin/orders/controller/admin_order_controller.dart';
import 'dart:ui' as ui;
import 'package:flutter/rendering.dart';
import 'package:dio/dio.dart' as dio;
import 'package:printing/printing.dart';
import 'package:vfoods/core/services/web_share_service.dart';
import 'package:vfoods/features/admin/invoice/utils/invoice_pdf_helper.dart';

class AdminInvoiceController extends GetxController {
  final apiService = DioClient().apiService;

  final userNameCtrl = TextEditingController();
  final userMobileCtrl = TextEditingController();
  final tableNumberCtrl = TextEditingController();
  final List<TextEditingController> itemNameCtrls = [];
  final List<TextEditingController> itemQtyCtrls = [];
  final List<TextEditingController> itemPriceCtrls = [];
  final List<TextEditingController> itemTotalCtrls = [];

  // Charge controllers
  final serviceChargeCtrl = TextEditingController();
  final tableChargeCtrl = TextEditingController();
  final discountCtrl = TextEditingController();
  RxString discountType = 'amount'.obs; // 'amount' or 'percentage'

  RxList<res.CreateInvoicesResponse> invoices =
      <res.CreateInvoicesResponse>[].obs;

  RxString selectedPaymentMethod = 'UPI'.obs;
  RxBool loading = false.obs;
  RxBool hasInvoice = false.obs;
  RxInt refreshTrigger = 0.obs;
  RxBool isWhatsAppCooldown = false.obs;
  RxInt whatsappCooldownSeconds = 0.obs;
  Timer? _cooldownTimer;

  AdminOrder? order;

  @override
  void onInit() {
    super.onInit();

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
    tableNumberCtrl.dispose();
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

    final auth = Get.find<AuthController>();
    userNameCtrl.text = auth.restaurant.value?.name ?? '';
    userMobileCtrl.text = order?.user?.mobile ?? '';
    tableNumberCtrl.text =
        order?.tableId?.tableNumber?.capitalizeFirstLetter() ?? 'T01';

    // Merge duplicate items before creating controllers
    final mergedItems = _mergeDuplicateItems(order?.items ?? []);

    // Update order items with merged items to keep UI in sync
    order!.items = mergedItems;

    for (var i in mergedItems) {
      final qty = i.quantity ?? 1;
      final price = i.priceAtOrderTime ?? 0;
      final total = qty * price;

      final itemName = i.menuItemId?.name ?? i.name ?? '';
      itemNameCtrls.add(TextEditingController(text: itemName));
      itemQtyCtrls.add(TextEditingController(text: qty.toString()));
      itemPriceCtrls.add(TextEditingController(text: price.toString()));
      itemTotalCtrls.add(TextEditingController(text: total.toString()));
    }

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

  // Helper function to merge duplicate items (same name, variant, price)
  List<Item> _mergeDuplicateItems(List<Item> items) {
    if (items.isEmpty) return items;

    Map<String, Item> mergedMap = {};

    for (var item in items) {
      // Create unique key based on name, variant, and price
      final itemName = item.menuItemId?.name ?? item.name ?? '';
      final key = '${itemName}_${item.variantLabel}_${item.priceAtOrderTime}';

      if (mergedMap.containsKey(key)) {
        // Item already exists, add quantities
        final existing = mergedMap[key]!;
        final newQuantity = (existing.quantity ?? 0) + (item.quantity ?? 0);

        // Create updated item with combined quantity
        mergedMap[key] = Item(
          menuItemId: existing.menuItemId,
          name: existing.name,
          variantLabel: existing.variantLabel,
          quantity: newQuantity,
          priceAtOrderTime: existing.priceAtOrderTime,
        );
      } else {
        // New item, add to map
        mergedMap[key] = item;
      }
    }

    return mergedMap.values.toList();
  }

  void updateItemTotal(int index) {
    final qty = double.tryParse(itemQtyCtrls[index].text) ?? 0;
    final price = double.tryParse(itemPriceCtrls[index].text) ?? 0;

    itemTotalCtrls[index].text = (qty * price).toStringAsFixed(2);
    updateCharges();
  }

  void updateCharges() {
    refreshTrigger.value++;
  }

  // ===================== CALCULATIONS =====================

  double get subTotal {
    double total = 0;
    for (var ctrl in itemTotalCtrls) {
      total += double.tryParse(ctrl.text) ?? 0;
    }
    return total;
  }

  double calculateChargeAmount(dynamic charge) {
    if (charge.type == 'percentage') {
      return subTotal * (charge.value ?? 0) / 100;
    } else {
      return (charge.value ?? 0).toDouble();
    }
  }

  double get grandTotal {
    final auth = Get.find<AuthController>();
    final paymentSettings = auth.paymentSettings.value;
    final charges = paymentSettings?.charges;
    double total = subTotal;

    // Add all active charges
    if (charges != null) {
      for (var charge in charges.where((c) => c.isActive == true)) {
        total += calculateChargeAmount(charge);
      }
    }

    // Add table charge
    final tableCharge = double.tryParse(tableChargeCtrl.text) ?? 0;
    total += tableCharge;

    // Calculate and subtract discount (support both amount and percentage)
    final discountValue = double.tryParse(discountCtrl.text) ?? 0;
    double discount = 0;

    if (discountType.value == 'percentage') {
      // Calculate percentage of subtotal + charges
      discount = (total * discountValue / 100);
    } else {
      // Direct amount
      discount = discountValue;
    }

    total -= discount;

    return total;
  }

  Future<void> handleCreateInvoice({bool navigateToPreview = true}) async {
    try {
      loading(true);
      final payment = req.Payment(
        method: selectedPaymentMethod.value.toLowerCase(),
        transactionId: _generateTxnId(),
      );

      final request = req.CreateInvoicesRequest(
          parentOrderId: order!.parentOrderId ?? order!.id,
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
      await _refreshOrders();

      if (navigateToPreview) {
        Get.to(
          () => AdminInvoicePreviewScreen(invoiceResponse: response),
          binding: BindingsBuilder.put(() => AdminInvoiceController()),
        );
      }
    } catch (e, stackTrace) {
      ErrorHandler.handleError(e, stackTrace: stackTrace);
    } finally {
      loading(false);
    }
  }

  Future<Uint8List> generatePdf(
      res.CreateInvoicesResponse invoiceResponse) async {
    final invoice = invoiceResponse.invoice;
    if (invoice == null) return Uint8List(0);

    final auth = Get.find<AuthController>();

    return generateCommonInvoicePdf(
      restaurantName: auth.restaurant.value?.name ?? '',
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

  String formatAmount(num? value) =>
      value == null ? '0.00' : value.toStringAsFixed(2);

  String _generateTxnId() =>
      'TXN${DateTime.now().millisecondsSinceEpoch}${Random().nextInt(999)}';

  Future<void> _refreshOrders() async {
    try {
      // Add delay to ensure backend has processed all related invoices (parent + children)
      await Future.delayed(const Duration(milliseconds: 500));
      final ctrl = Get.find<AdminOrderController>();
      await ctrl.fetchOrders(showLoading: false);
    } catch (_) {}
  }

  Future<Uint8List?> captureInvoiceAsImage(GlobalKey invoiceKey) async {
    try {
      Get.dialog(
        Center(
          child: Card(
            child: Padding(
              padding: const EdgeInsets.all(24.0),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const CircularProgressIndicator(),
                  const SizedBox(height: 16),
                  Text(AppStrings.preparingInvoice.tr),
                ],
              ),
            ),
          ),
        ),
        barrierDismissible: false,
      );

      await Future.delayed(const Duration(milliseconds: 500));

      final boundary = invoiceKey.currentContext?.findRenderObject()
          as RenderRepaintBoundary?;

      if (boundary == null) {
        throw Exception('Could not capture invoice');
      }

      final image = await boundary.toImage(pixelRatio: 3.0);
      final byteData = await image.toByteData(format: ui.ImageByteFormat.png);

      Get.back();

      if (byteData == null) {
        throw Exception('Failed to convert image to bytes');
      }

      return byteData.buffer.asUint8List();
    } catch (e) {
      if (Get.isDialogOpen ?? false) {
        Get.back();
      }
      Helpers.showSnackBar('Failed to capture invoice: $e');
      return null;
    }
  }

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
      final imageBytes = await captureInvoiceAsImage(invoiceKey);
      if (imageBytes == null) return;

      Get.dialog(
        Center(
          child: Card(
            child: Padding(
              padding: const EdgeInsets.all(24.0),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const CircularProgressIndicator(),
                  const SizedBox(height: 16),
                  Text(AppStrings.sendingInvoiceViaWhatsApp.tr),
                ],
              ),
            ),
          ),
        ),
        barrierDismissible: false,
      );

      final multipartFile = dio.MultipartFile.fromBytes(
        imageBytes,
        filename: 'invoice_${invoice.id}.png',
        contentType: MediaType('image', 'png'),
      );

      String mobile = invoice.user?.mobile ?? '';
      if (mobile.length == 10) {
        mobile = '+91$mobile';
      }

      String orderNo = order?.orderNumber ?? invoice.id ?? '';

      final response = await apiService.sendInvoiceOnWhatsapp(
        mobile,
        invoice.user?.name ?? 'Customer',
        orderNo,
        invoice.charges?.grandTotal?.toStringAsFixed(2) ?? '0.00',
        [multipartFile],
      );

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
    tableNumberCtrl.clear();
    itemNameCtrls.clear();
    itemQtyCtrls.clear();
    itemPriceCtrls.clear();
    itemTotalCtrls.clear();
    selectedPaymentMethod('UPI');
  }

  void _startWhatsAppCooldown() {
    isWhatsAppCooldown.value = true;
    whatsappCooldownSeconds.value = 300;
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

  Future<Uint8List?> _generatePdfWithLoading(res.Invoice? invoice) async {
    try {
      Get.dialog(
        Center(
          child: Card(
            child: Padding(
              padding: const EdgeInsets.all(24.0),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const CircularProgressIndicator(),
                  const SizedBox(height: 16),
                  Text(AppStrings.generatingPdf.tr),
                ],
              ),
            ),
          ),
        ),
        barrierDismissible: false,
      );

      final pdfData = await InvoicePdfHelper.generatePdf(invoice);

      Get.back();

      return pdfData;
    } catch (e) {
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

      if (kIsWeb) {
        final success = await WebShareService.sharePdf(
          bytes: pdfData,
          filename: filename,
        );
        if (!success) {
          Helpers.showSnackBar('Failed to share invoice');
        }
      } else {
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
        Get.dialog(
          Center(
            child: Card(
              child: Padding(
                padding: const EdgeInsets.all(24.0),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const CircularProgressIndicator(),
                    const SizedBox(height: 16),
                    Text(AppStrings.downloading.tr),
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

  void viewExistingInvoice() {
    if (order != null) {
      Get.find<AdminOrderController>().handleInvoiceButtonClick(order!);
    }
  }
}
