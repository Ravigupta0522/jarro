import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:vfoods/core/helpers/exports.dart' hide FontWeight;
import 'package:vfoods/core/models/response_model/invoice/user_invoice_details_response.dart'
    as invoice_model;
import 'package:vfoods/features/jarro_user/user_invoice/view/widgets/pdf_sections/invoice_charges_section.dart';
import 'package:vfoods/features/jarro_user/user_invoice/view/widgets/pdf_sections/invoice_footer_section.dart';
import 'package:vfoods/features/jarro_user/user_invoice/view/widgets/pdf_sections/invoice_header_section.dart';
import 'package:vfoods/features/jarro_user/user_invoice/view/widgets/pdf_sections/invoice_items_table.dart';
import 'package:vfoods/features/jarro_user/user_invoice/view/widgets/pdf_sections/invoice_meta_row.dart';

class InvoicePdfGenerator {
  static Future<Uint8List> generate(invoice_model.Data invoice) async {
    final pdf = pw.Document();

    final restaurantName =
        invoice.restaurant?.name ?? AppStrings.defaultRestaurantName;
    final restaurantAddress = invoice.restaurant?.address ?? '';
    final restaurantPhone = invoice.restaurant?.phone ?? '';

    pdf.addPage(
      pw.Page(
        pageFormat:
            const PdfPageFormat(80 * 2.83, double.infinity, marginAll: 5),
        build: (context) {
          return pw.Column(
            crossAxisAlignment: pw.CrossAxisAlignment.center,
            children: [
              buildInvoiceHeader(
                restaurantName: restaurantName,
                restaurantAddress: restaurantAddress,
                restaurantPhone: restaurantPhone,
              ),
              buildInvoiceMetaRow(invoice),
              buildInvoiceItemsTable(invoice.items ?? []),
              buildInvoiceChargesSection(invoice.charges),
              buildInvoiceFooter(invoice),
            ],
          );
        },
      ),
    );

    return pdf.save();
  }
}
