import 'package:pdf/widgets.dart' as pw;
import 'package:vfoods/core/helpers/exports.dart' hide FontWeight;
import 'package:vfoods/core/models/response_model/invoice/user_invoice_details_response.dart'
    as invoice_model;

/// Payment mode + thank you footer
pw.Widget buildInvoiceFooter(invoice_model.Data invoice) {
  return pw.Column(
    children: [
      pw.Center(
        child: pw.Text(
          AppStrings.paymentMode,
          style: pw.TextStyle(
            fontSize: 11,
            fontWeight: pw.FontWeight.bold,
          ),
        ),
      ),
      pw.SizedBox(height: 4),
      pw.Center(
        child: pw.Text(
          '${invoice.payment?.method?.capitalizeFirstLetter() ?? AppStrings.cash} : ${invoice.charges?.grandTotal?.toStringAsFixed(2) ?? '0.00'}',
          style: const pw.TextStyle(fontSize: 10),
        ),
      ),
      pw.SizedBox(height: 14),
      pw.Center(
        child: pw.Text(
          AppStrings.thankYouVisitAgain,
          style: pw.TextStyle(
            fontSize: 11,
            fontWeight: pw.FontWeight.bold,
          ),
        ),
      ),
      pw.SizedBox(height: 4),
      pw.Center(
        child: pw.Text(
          AppStrings.poweredByJarro,
          style: const pw.TextStyle(fontSize: 9),
        ),
      ),
    ],
  );
}
