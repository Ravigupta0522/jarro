import 'dart:math';

import 'package:vfoods/core/helpers/exports.dart';
import 'package:vfoods/core/models/request_model/invoice/create_invoice_req.dart'
    as req;
import 'package:vfoods/core/models/response_model/admin_order/admin_order_response.dart';
import '../../../../core/models/response_model/admin_order/create_invoice_response.dart'
    as res;

class InvoiceController extends GetxController {
  final apiService = DioClient().apiService;
  final TextEditingController userNameCtrl = TextEditingController();
  final TextEditingController userMobileCtrl = TextEditingController();
  final TextEditingController notesCtrl = TextEditingController();

  // items controllers (dynamic rows)
  final List<TextEditingController> itemNameCtrls = [];
  final List<TextEditingController> itemQtyCtrls = [];
  final List<TextEditingController> itemPriceCtrls = [];
  final List<TextEditingController> itemTotalCtrls = [];

  RxBool loading = false.obs;
  RxList<res.CreateInvoicesResponse> invoices =
      <res.CreateInvoicesResponse>[].obs;

  // 🔹 init controllers with order data
  void initControllers(dynamic order) {
    if (itemNameCtrls.isNotEmpty) return;

    userNameCtrl.text = order.user?.name ?? "";
    userMobileCtrl.text = order.user?.mobile ?? "";

    order.items?.forEach((i) {
      final qty = i.quantity ?? 0;
      final price = i.priceAtOrderTime ?? 0;
      final total = qty * price;

      itemNameCtrls.add(TextEditingController(text: i.menuItemId?.name ?? ""));
      itemQtyCtrls.add(TextEditingController(text: "$qty"));
      itemPriceCtrls.add(TextEditingController(text: "$price"));
      itemTotalCtrls.add(TextEditingController(text: "$total"));
    });
  }

//create invoice
  Future<void> handleCreateInvoice(AdminOrder order) async {
    try {
      loading(true);

      debugPrint("➡️ Create Invoice tapped for Order ID: ${order.id}");

      // 🟢 Prepare Items
      List<req.Item> invoiceItems = [];
      for (int i = 0; i < order.items!.length; i++) {
        final item = order.items![i];
        final qty = int.tryParse(itemQtyCtrls[i].text) ?? 0;
        final price = int.tryParse(itemPriceCtrls[i].text) ?? 0;

        invoiceItems.add(
          req.Item(
            orderId: order.id,
            menuItemId: item.menuItemId?.id,
            name: itemNameCtrls[i].text,
            variantLabel: itemNameCtrls[i].text,
            quantity: qty,
            priceAtOrderTime: price.toDouble(),
            total: qty * price.toDouble(),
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
      req.Payment? invoicePayment;
      if (order.payment != null) {
        invoicePayment = req.Payment(
          method: 'upi',
          status: 'paid',
          transactionId: getTransactionId(),
          paidAmount: order.charges?.grandTotal ?? 0.0,
        );
      }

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

      debugPrint("✅ Invoice Created: ${response.toJson()}");

      invoices.add(response);
      Helpers.showSnackBar("Invoice created successfully ✅");
      Get.back();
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

  // 🔹 get invoices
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

  void resetForm() {
    userNameCtrl.clear();
    userMobileCtrl.clear();
    notesCtrl.clear();
    itemNameCtrls.clear();
    itemQtyCtrls.clear();
    itemPriceCtrls.clear();
    itemTotalCtrls.clear();
  }

  @override
  void onClose() {
    userNameCtrl.dispose();
    userMobileCtrl.dispose();
    notesCtrl.dispose();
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
