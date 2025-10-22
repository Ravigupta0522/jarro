import 'package:vfoods/core/helpers/exports.dart';
import 'package:vfoods/core/models/response_model/invoice/user_invoice_details_response.dart';

import 'package:printing/printing.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../admin/invoice/utils/common_invoice_pdf_utils.dart';

class UserInvoiceController extends GetxController {
  Future<void> shareInvoicePdf(
      UserInvoiceDetailsResponse invoiceResponse) async {
    final invoice = invoiceResponse.data;
    final pdfBytes = await generateCommonInvoicePdf(
      restaurantName: invoice?.restaurant?.name ?? '',
      restaurantAddress: invoice?.restaurant?.address ?? '',
      invoiceId: invoice?.invoiceId ?? '',
      customerName: invoice?.customer?.name ?? '',
      customerMobile: invoice?.customer?.mobile ?? '',
      invoiceDate: invoice?.invoiceDate ?? DateTime.now(),
      items: (invoice?.items ?? [])
          .map((item) => {
                'name': item.name,
                'quantity': item.quantity,
                'price': item.priceAtOrderTime,
                'total': item.total,
              })
          .toList(),
      charges: {
        'subTotal': invoice?.charges?.subTotal,
        'taxes': invoice?.charges?.taxes
            ?.map((tax) => {
                  'name': tax.name,
                  'percentage': tax.percentage,
                  'amount': tax.amount,
                })
            .toList(),
        'serviceCharge': invoice?.charges?.serviceCharge,
        'tableCharge': invoice?.charges?.tableCharge,
        'discount': invoice?.charges?.discount,
        'grandTotal': invoice?.charges?.grandTotal,
      },
      payment: {
        'method': invoice?.payment?.method,
        'status': invoice?.payment?.status,
      },
    );
    await Printing.sharePdf(bytes: pdfBytes, filename: 'invoice.pdf');
  }

  Future<void> sendInvoiceOnWhatsApp(
      UserInvoiceDetailsResponse invoiceResponse) async {
    final invoice = invoiceResponse.data;
    final message =
        'Invoice from ${invoice?.restaurant?.name ?? ''}\nAddress: ${(invoice?.restaurant?.address ?? '').replaceAll('\n', ' ')}\nInvoice ID: ${invoice?.invoiceId ?? ''}\nCustomer: ${invoice?.customer?.name ?? ''}\nMobile: ${invoice?.customer?.mobile ?? ''}\nDate: ${Helpers.format(invoice?.invoiceDate, pattern: "dd MMM yyyy")}\nGrand Total: ₹${invoice?.charges?.grandTotal ?? 0}';
    final url = 'https://wa.me/?text=${Uri.encodeComponent(message)}';
    if (await canLaunchUrl(Uri.parse(url))) {
      await launchUrl(Uri.parse(url), mode: LaunchMode.externalApplication);
    } else {
      Helpers.showSnackBar('Could not open WhatsApp');
    }
  }
}
