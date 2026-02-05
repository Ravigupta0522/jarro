import 'package:pdf/widgets.dart' as pw;
import 'package:vfoods/core/helpers/app_strings.dart';

class PdfInvoiceInfo extends pw.StatelessWidget {
  final String invoiceId;
  final String date;
  final String customerName;
  final String customerMobile;

  PdfInvoiceInfo({
    required this.invoiceId,
    required this.date,
    required this.customerName,
    required this.customerMobile,
  });

  @override
  pw.Widget build(pw.Context context) {
    return pw.Column(
      children: [
        pw.Row(
          mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
          children: [
            pw.Column(
              crossAxisAlignment: pw.CrossAxisAlignment.start,
              children: [
                pw.Text(
                  '${AppStrings.invoiceNumber}: $invoiceId',
                  style: const pw.TextStyle(fontSize: 9),
                ),
                pw.Text(
                  '${AppStrings.name}: $customerName',
                  style: const pw.TextStyle(fontSize: 9),
                ),
              ],
            ),
            pw.Column(
              crossAxisAlignment: pw.CrossAxisAlignment.end,
              children: [
                pw.Text(
                  date,
                  style: const pw.TextStyle(fontSize: 9),
                ),
                pw.Text(
                  '${AppStrings.mobile}: $customerMobile',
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
}
