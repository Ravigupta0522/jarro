import 'package:vfoods/core/models/response_model/admin_order/create_invoice_response.dart';
import 'package:vfoods/core/helpers/exports.dart';
import 'package:vfoods/features/admin/invoice/utils/common_invoice_pdf_utils.dart';

class AdminInvoiceController extends GetxController {
  String formatAmount(num? value) {
    if (value == null) return '0.00';
    return value.toStringAsFixed(2);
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
}
