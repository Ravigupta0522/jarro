import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:vfoods/core/helpers/exports.dart';
import 'package:vfoods/core/models/response_model/admin_order/create_invoice_response.dart';
import 'package:vfoods/features/admin/invoice/utils/pdf_widgets/pdf_charges_section.dart';
import 'package:vfoods/features/admin/invoice/utils/pdf_widgets/pdf_footer.dart';
import 'package:vfoods/features/admin/invoice/utils/pdf_widgets/pdf_header.dart';
import 'package:vfoods/features/admin/invoice/utils/pdf_widgets/pdf_invoice_info.dart';
import 'package:vfoods/features/admin/invoice/utils/pdf_widgets/pdf_items_table.dart';

class InvoicePdfHelper {
  static Future<Uint8List> generatePdf(Invoice? invoice) async {
    final pdf = pw.Document();
    if (invoice == null) return pdf.save();

    final authController = Get.find<AuthController>();
    final restaurant = authController.restaurant.value;
    final user = authController.user.value;
    final paymentSettings = authController.paymentSettings.value;

    final restaurantName = restaurant?.name?.capitalizeFirstLetter() ?? '';
    final restaurantAddress = restaurant?.address ?? '';
    final restaurantPhone = restaurant?.phone ?? '';
    final restaurantEmail = user?.email?.capitalizeFirstLetter() ?? '';
    final gstNumber = paymentSettings?.gstNumber;

    pdf.addPage(
      pw.Page(
        pageFormat:
            const PdfPageFormat(80 * 2.83, double.infinity, marginAll: 5),
        build: (context) {
          return pw.Column(
            crossAxisAlignment: pw.CrossAxisAlignment.center,
            children: [
              PdfHeader(
                restaurantName: restaurantName,
                restaurantAddress: restaurantAddress,
                restaurantPhone: restaurantPhone,
                restaurantEmail: restaurantEmail,
                gstNumber: gstNumber,
              ),
              PdfInvoiceInfo(
                invoiceId: invoice.id?.substring(0, 8) ?? 'N/A',
                date: Helpers.format(DateTime.now(),
                    pattern: 'dd-MM-yyyy hh:mm a'),
                customerName: invoice.user?.name ?? 'Guest',
                customerMobile: invoice.user?.mobile ?? 'N/A',
              ),
              pw.SizedBox(height: 8),
              PdfItemsTable(
                items: invoice.items ?? [],
                subTotal: invoice.charges?.subTotal?.toStringAsFixed(0) ?? '0',
              ),
              pw.SizedBox(height: 5),
              PdfChargesSection(
                charges: invoice.charges,
              ),
              pw.SizedBox(height: 8),
              PdfFooter(
                grandTotal: invoice.charges?.grandTotal ?? 0.0,
                paymentMethod: invoice.payment?.method,
              ),
            ],
          );
        },
      ),
    );

    return pdf.save();
  }
}
