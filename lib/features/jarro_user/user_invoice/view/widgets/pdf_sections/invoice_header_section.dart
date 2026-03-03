import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:vfoods/core/helpers/exports.dart' hide FontWeight;

/// Header section: logo circle + restaurant name + address + phone
pw.Widget buildInvoiceHeader({
  required String restaurantName,
  required String restaurantAddress,
  required String restaurantPhone,
}) {
  return pw.Column(
    crossAxisAlignment: pw.CrossAxisAlignment.center,
    children: [
      // Logo Circle
      pw.Container(
        width: 60,
        height: 60,
        decoration: const pw.BoxDecoration(
          color: PdfColors.grey800,
          shape: pw.BoxShape.circle,
        ),
        child: pw.Center(
          child: pw.Text(
            restaurantName.substring(0, 1).toUpperCase(),
            style: pw.TextStyle(
              fontSize: 32,
              fontWeight: pw.FontWeight.bold,
              color: PdfColors.white,
            ),
          ),
        ),
      ),
      pw.SizedBox(height: 8),
      pw.Center(
        child: pw.Text(
          restaurantName,
          textAlign: pw.TextAlign.center,
          style: pw.TextStyle(
            fontSize: 16,
            fontWeight: pw.FontWeight.bold,
          ),
        ),
      ),
      pw.SizedBox(height: 4),
      pw.Text(
        restaurantAddress.replaceAll('\n', ', '),
        style: const pw.TextStyle(fontSize: 9),
        textAlign: pw.TextAlign.center,
      ),
      if (restaurantPhone.isNotEmpty)
        pw.Text(
          '${AppStrings.tel}${AppStrings.colon} $restaurantPhone',
          style: const pw.TextStyle(fontSize: 9),
        ),
      pw.SizedBox(height: 8),
      pw.Text(
        AppStrings.invoiceHeader,
        style: pw.TextStyle(
          fontSize: 12,
          fontWeight: pw.FontWeight.bold,
        ),
      ),
      pw.SizedBox(height: 8),
    ],
  );
}
