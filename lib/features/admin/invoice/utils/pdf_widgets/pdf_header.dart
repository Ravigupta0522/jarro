import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:vfoods/core/helpers/app_strings.dart';

class PdfHeader extends pw.StatelessWidget {
  final String restaurantName;
  final String restaurantAddress;
  final String restaurantPhone;
  final String restaurantEmail;
  final String? gstNumber;

  PdfHeader({
    required this.restaurantName,
    required this.restaurantAddress,
    required this.restaurantPhone,
    required this.restaurantEmail,
    this.gstNumber,
  });

  @override
  pw.Widget build(pw.Context context) {
    return pw.Column(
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
              restaurantName.isNotEmpty
                  ? restaurantName.substring(0, 1).toUpperCase()
                  : 'R',
              style: pw.TextStyle(
                fontSize: 32,
                fontWeight: pw.FontWeight.bold,
                color: PdfColors.white,
              ),
            ),
          ),
        ),
        pw.SizedBox(height: 8),

        // Restaurant Name (Centered)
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

        // Restaurant Details
        if (restaurantAddress.isNotEmpty)
          pw.Text(
            restaurantAddress.replaceAll('\n', ', '),
            style: const pw.TextStyle(fontSize: 9),
            textAlign: pw.TextAlign.center,
          ),
        if (restaurantPhone.isNotEmpty)
          pw.Text(
            '${AppStrings.tel}: $restaurantPhone',
            style: const pw.TextStyle(fontSize: 9),
            textAlign: pw.TextAlign.center,
          ),
        if (restaurantEmail.isNotEmpty)
          pw.Text(
            '${AppStrings.email}: $restaurantEmail',
            style: const pw.TextStyle(fontSize: 9),
            textAlign: pw.TextAlign.center,
          ),
        if (gstNumber != null && gstNumber!.isNotEmpty)
          pw.Text(
            '${AppStrings.gstNumber}: $gstNumber',
            style: const pw.TextStyle(fontSize: 9),
            textAlign: pw.TextAlign.center,
          ),
        pw.SizedBox(height: 8),

        // INVOICE Header
        pw.Text(
          AppStrings.invoiceHeader,
          style: pw.TextStyle(
            fontSize: 14,
            fontWeight: pw.FontWeight.bold,
          ),
        ),
        pw.SizedBox(height: 8),
      ],
    );
  }
}
