import 'dart:math';
import 'package:vfoods/core/helpers/exports.dart';
import 'package:vfoods/core/models/request_model/invoice/create_invoice_req.dart'
    as req;
import 'package:vfoods/core/models/response_model/admin_order/admin_order_response.dart';
import 'package:vfoods/core/models/response_model/admin_order/create_invoice_response.dart'
    as res;
import 'package:vfoods/features/admin/invoice/invoice_preview_screen.dart';
import 'package:vfoods/features/admin/invoice/utils/common_invoice_pdf_utils.dart';
import 'package:vfoods/features/admin/orders/admin_order_controller.dart';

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

  AdminOrder? order;

  Rx<req.Charges> charges = req.Charges(
    subTotal: 0,
    serviceCharge: 0,
    tableCharge: 0,
    discount: 0,
    taxes: [
      req.Tax(name: "GST", percentage: 5, amount: 0),
      req.Tax(name: "Service Tax", percentage: 2, amount: 0),
    ],
    grandTotal: 0,
  ).obs;

  @override
  void onInit() {
    super.onInit();
    // Handle both cases: invoice creation from order and invoice preview from manual billing
    if (Get.arguments != null && Get.arguments is AdminOrder) {
      order = Get.arguments as AdminOrder;
      hasInvoice.value =
          order!.invoiceId != null && order!.invoiceId!.isNotEmpty;
      _initControllers();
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
    super.onClose();
  }

  // -------------------- Init --------------------
  void _initControllers() {
    if (order == null) return;

    userNameCtrl.text = order?.user?.name ?? '';
    userMobileCtrl.text = order?.user?.mobile ?? '';

    order?.items?.forEach((i) {
      final qty = i.quantity ?? 1;
      final price = i.priceAtOrderTime ?? 0;
      final total = qty * price;

      itemNameCtrls.add(TextEditingController(text: i.menuItemId?.name ?? ''));
      itemQtyCtrls.add(TextEditingController(text: qty.toString()));
      itemPriceCtrls.add(TextEditingController(text: price.toString()));
      itemTotalCtrls.add(TextEditingController(text: total.toString()));
    });

    // Initialize charge controllers
    serviceChargeCtrl.text = (order?.charges?.serviceCharge ?? 0).toString();
    tableChargeCtrl.text = (order?.charges?.tableCharge ?? 0).toString();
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
    double subTotal = 0;

    for (final t in itemTotalCtrls) {
      subTotal += double.tryParse(t.text) ?? 0;
    }

    charges.update((c) {
      if (c == null) return;

      c.subTotal = subTotal;

      // Read from controllers
      c.serviceCharge = double.tryParse(serviceChargeCtrl.text) ?? 0;
      c.tableCharge = double.tryParse(tableChargeCtrl.text) ?? 0;
      c.discount = double.tryParse(discountCtrl.text) ?? 0;

      double taxAmount = 0;
      c.taxes?.forEach((t) {
        t.amount = subTotal * (t.percentage ?? 0) / 100;
        taxAmount += t.amount ?? 0;
      });

      c.grandTotal = subTotal +
          (c.serviceCharge ?? 0) +
          (c.tableCharge ?? 0) +
          taxAmount -
          (c.discount ?? 0);
    });
  }

  // -------------------- Create Invoice --------------------
  Future<void> handleCreateInvoice() async {
    if (order == null) {
      Helpers.showSnackBar("Order not found");
      return;
    }

    try {
      loading(true);

      final invoiceItems = List.generate(order!.items!.length, (i) {
        final item = order!.items![i];
        final qty = int.tryParse(itemQtyCtrls[i].text) ?? 0;
        final price = (double.tryParse(itemPriceCtrls[i].text) ?? 0).round();

        return req.InvoiceOrderItem(
          orderId: order!.id,
          menuItemId: item.menuItemId?.id,
          name: itemNameCtrls[i].text,
          variantLabel: itemNameCtrls[i].text,
          quantity: qty,
          priceAtOrderTime: price,
          total: qty * price,
        );
      });

      final payment = req.Payment(
        method: selectedPaymentMethod.value.toLowerCase(),
        status: selectedPaymentMethod.value.toLowerCase() == 'cash'
            ? 'paid'
            : 'pending',
        transactionId: _generateTxnId(),
        paidAmount: charges.value.grandTotal?.round(),
      );

      final request = req.CreateInvoicesRequest(
        parentOrderId: order!.id,
        tableId: order!.tableId?.id ?? order!.tableId?.tableNumber,
        user: req.User(
          name: userNameCtrl.text,
          mobile: userMobileCtrl.text,
        ),
        items: invoiceItems,
        charges: charges.value,
        payment: payment,
      );

      final response = await apiService.createInvoice(request);
      invoices.add(response);

      if (response.invoice?.id != null) {
        hasInvoice(true);
        order!.invoiceId = response.invoice!.id;
      }

      Helpers.showSnackBar("Invoice created successfully ✅");

      // Refresh orders list to get updated status from backend
      await _refreshOrders();

      Get.off(() => AdminInvoicePreviewScreen(invoiceResponse: response));
    } catch (e) {
      ErrorHandler.handleError(e);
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
        'taxes': invoice.charges?.taxes
            ?.map((t) => {
                  'name': t.name,
                  'percentage': t.percentage,
                  'amount': t.amount,
                })
            .toList(),
        'serviceCharge': invoice.charges?.serviceCharge,
        'tableCharge': invoice.charges?.tableCharge,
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

  void resetForm() {
    userNameCtrl.clear();
    userMobileCtrl.clear();
    itemNameCtrls.clear();
    itemQtyCtrls.clear();
    itemPriceCtrls.clear();
    itemTotalCtrls.clear();
    selectedPaymentMethod('Cash');
  }
}
