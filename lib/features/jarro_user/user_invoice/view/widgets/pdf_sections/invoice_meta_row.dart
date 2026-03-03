import 'package:pdf/widgets.dart' as pw;
import 'package:vfoods/core/helpers/exports.dart' hide FontWeight;
import 'package:vfoods/core/models/response_model/invoice/user_invoice_details_response.dart'
    as invoice_model;

/// Customer info row: name, invoice id, mobile, date
pw.Widget buildInvoiceMetaRow(invoice_model.Data invoice) {
  return pw.Column(
    children: [
      pw.Row(
        mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
        children: [
          pw.Column(
            crossAxisAlignment: pw.CrossAxisAlignment.start,
            children: [
              pw.Text(
                '${AppStrings.keyName}${AppStrings.colon} ${invoice.customer?.name ?? AppStrings.guest}',
                style: const pw.TextStyle(fontSize: 9),
              ),
              pw.Text(
                '${AppStrings.invoice}${AppStrings.colon} ${invoice.invoiceId?.substring(0, 8) ?? AppStrings.na}',
                style: const pw.TextStyle(fontSize: 9),
              ),
            ],
          ),
          pw.Column(
            crossAxisAlignment: pw.CrossAxisAlignment.end,
            children: [
              pw.Text(
                '${AppStrings.mobile}${AppStrings.colon} ${invoice.customer?.mobile ?? AppStrings.na}',
                style: const pw.TextStyle(fontSize: 9),
              ),
              pw.Text(
                Helpers.format(invoice.invoiceDate,
                    pattern: AppStrings.dateTimeFormat),
                style: const pw.TextStyle(fontSize: 9),
              ),
            ],
          ),
        ],
      ),
      pw.SizedBox(height: 8),
    ],
  );
}
