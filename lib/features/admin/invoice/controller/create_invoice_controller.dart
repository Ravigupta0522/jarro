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

import '../../../../core/models/response_model/admin_order/create_invoice_response.dart';

class AdminInvoiceController extends GetxController {
  final apiService = DioClient().apiService;
  final TextEditingController userNameCtrl = TextEditingController();
  final TextEditingController userMobileCtrl = TextEditingController();
  final List<TextEditingController> itemNameCtrls = [];
  final List<TextEditingController> itemQtyCtrls = [];
  final List<TextEditingController> itemPriceCtrls = [];
  final List<TextEditingController> itemTotalCtrls = [];

  RxList<res.CreateInvoicesResponse> invoices =
      <res.CreateInvoicesResponse>[].obs;
  RxString selectedPaymentMethod = 'Cash'.obs;
  RxBool loading = false.obs;
  late AdminOrder order;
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
    order = Get.arguments as AdminOrder;
    initControllers();
  }

  void initControllers() {
    userNameCtrl.text = order.user?.name ?? '';
    userMobileCtrl.text = order.user?.mobile ?? '';

    order.items?.forEach((i) {
      final qty = i.quantity ?? 1;
      final price = i.priceAtOrderTime ?? 0;
      final total = qty * price;

      itemNameCtrls.add(TextEditingController(text: i.menuItemId?.name ?? ''));
      itemQtyCtrls.add(TextEditingController(text: qty.toString()));
      itemPriceCtrls.add(TextEditingController(text: price.toString()));
      itemTotalCtrls.add(TextEditingController(text: total.toString()));
    });
  }

  // Update item total
  void updateItemTotal(int index) {
    final qty = double.tryParse(itemQtyCtrls[index].text) ?? 0.0;
    final price = double.tryParse(itemPriceCtrls[index].text) ?? 0.0;

    final total = qty * price;
    itemTotalCtrls[index].text = total.toStringAsFixed(2);

    updateCharges();
  }

  void updateCharges() {
    double subTotal = 0;

    for (var t in itemTotalCtrls) {
      subTotal += double.tryParse(t.text) ?? 0;
    }

    charges.update((c) {
      if (c == null) return;

      c.subTotal = subTotal;

      double taxAmount = 0.0;
      c.taxes?.forEach((t) {
        t.amount = (subTotal * (t.percentage ?? 0) / 100);
        taxAmount += t.amount ?? 0.0;
      });

      c.grandTotal = subTotal +
          (c.serviceCharge ?? 0) +
          (c.tableCharge ?? 0) +
          taxAmount -
          (c.discount ?? 0);
    });
  }

//create invoice
  Future<void> handleCreateInvoice() async {
    try {
      loading(true);

      // 🟢 Prepare Items
      List<req.InvoiceOrderItem> invoiceItems = [];
      for (int i = 0; i < order.items!.length; i++) {
        final item = order.items![i];
        final qty = int.tryParse(itemQtyCtrls[i].text) ?? 0;
        final price = (double.tryParse(itemPriceCtrls[i].text) ?? 0.0).round();
        final total =
            (qty * (double.tryParse(itemPriceCtrls[i].text) ?? 0.0)).round();

        invoiceItems.add(
          req.InvoiceOrderItem(
            orderId: order.id,
            menuItemId: item.menuItemId?.id,
            name: itemNameCtrls[i].text,
            variantLabel: itemNameCtrls[i].text,
            quantity: qty,
            priceAtOrderTime: price,
            total: total,
          ),
        );
      }

      // 🟢 Prepare Charges
      req.Charges? invoiceCharges;
      if (order.charges != null) {
        invoiceCharges = req.Charges(
          subTotal: order.charges!.subTotal,
          serviceCharge: order.charges!.serviceCharge,
          tableCharge: order.charges!.tableCharge,
          discount: order.charges!.discount,
          grandTotal: order.charges!.grandTotal,
          taxes: order.charges!.taxes?.map((t) {
            return req.Tax(
              name: t.name,
              percentage: t.percentage?.round(),
              amount: t.amount?.toDouble(),
            );
          }).toList(),
        );
      }

      // 🟢 Prepare Payment
      req.Payment invoicePayment = req.Payment(
        method: selectedPaymentMethod.value.toLowerCase(),
        status: selectedPaymentMethod.value.toLowerCase() == 'cash'
            ? 'paid'
            : 'pending',
        transactionId: selectedPaymentMethod.value.toLowerCase() != 'cash'
            ? 'TXN${DateTime.now().millisecondsSinceEpoch}'
            : 'CASH${DateTime.now().millisecondsSinceEpoch}',
        paidAmount: order.charges?.grandTotal?.round(),
      );

      // 🟢 Final Request
      final request = req.CreateInvoicesRequest(
        parentOrderId: order.id,
        tableId: order.tableId?.id ?? order.tableId?.tableNumber,
        user: req.User(
          name: userNameCtrl.text,
          mobile: userMobileCtrl.text,
        ),
        items: invoiceItems,
        charges: invoiceCharges,
        payment: invoicePayment,
      );

      debugPrint("📤 Invoice Request Payload: ${request.toJson()}");

      final response = await apiService.createInvoice(request);

      debugPrint("✅ Invoice Created: \\${response.toJson()}");

      invoices.add(response);
      Helpers.showSnackBar("Invoice created successfully ✅");

      // Update order status
      try {
        if (order.id != null) {
          final adminOrderController = Get.find<AdminOrderController>();

          await adminOrderController.updateOrderStatus(
              order.id!, OrderStatus.completed);
        }
      } catch (e) {
        debugPrint('Failed to update order status: \\${e.toString()}');
      }

      // Open invoice preview screen with PDF
      if (response.invoice != null) {
        Get.to(() => AdminInvoicePreviewScreen(invoiceResponse: response));
      }
    } catch (e, st) {
      debugPrint("❌ Error creating invoice: $e");
      debugPrintStack(stackTrace: st);
      ErrorHandler.handleError(e);
    } finally {
      loading(false);
    }
  }

  String getTransactionId() {
    var rng = Random();
    String code = '';
    for (var i = 0; i < 10; i++) {
      code += rng.nextInt(9).toString();
    }
    return code;
  }

  // 🔹 Get invoices list
  Future<void> getInvoices() async {
    try {
      loading(true);
      var resData = await apiService.getInvoices(
        userName: userNameCtrl.text.trim(),
        userMobile: userMobileCtrl.text.trim(),
      );
      invoices.assignAll(resData.data!
          .map((e) => res.CreateInvoicesResponse.fromJson(e.toJson()))
          .toList());
    } catch (e) {
      ErrorHandler.handleError(e);
    } finally {
      loading(false);
    }
  }

  Future<Uint8List> generatePdf(CreateInvoicesResponse invoiceResponse) async {
    final invoice = invoiceResponse.invoice;
    if (invoice == null) return Uint8List(0);
    AuthController authController = Get.find<AuthController>();
    return await generateCommonInvoicePdf(
      restaurantName: authController.user.value?.username ?? '',
      restaurantAddress: '',
      invoiceId: invoice.id ?? '',
      customerName: invoice.user?.name ?? '',
      customerMobile: invoice.user?.mobile ?? '',
      invoiceDate: DateTime.now(),
      items: (invoice.items ?? [])
          .map((item) => {
                'name': item.name,
                'quantity': item.quantity,
                'price': item.priceAtOrderTime,
                'total': item.total,
              })
          .toList(),
      charges: {
        'subTotal': invoice.charges?.subTotal,
        'taxes': invoice.charges?.taxes
            ?.map((tax) => {
                  'name': tax.name,
                  'percentage': tax.percentage,
                  'amount': tax.amount,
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

  // 🔹 Reset Form
  void resetForm() {
    userNameCtrl.clear();
    userMobileCtrl.clear();
    itemNameCtrls.clear();
    itemQtyCtrls.clear();
    itemPriceCtrls.clear();
    itemTotalCtrls.clear();
    selectedPaymentMethod('Cash');
  }

  @override
  void onClose() {
    userNameCtrl.dispose();
    userMobileCtrl.dispose();
    for (var c in [
      ...itemNameCtrls,
      ...itemQtyCtrls,
      ...itemPriceCtrls,
      ...itemTotalCtrls
    ]) {
      c.dispose();
    }
    super.onClose();
  }
}
