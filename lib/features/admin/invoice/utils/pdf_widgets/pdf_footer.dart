import 'package:pdf/widgets.dart' as pw;
import 'package:vfoods/core/helpers/app_strings.dart';
import 'package:vfoods/core/helpers/exports.dart';

class PdfFooter extends pw.StatelessWidget {
  final double grandTotal;
  final String? paymentMethod;

  PdfFooter({
    required this.grandTotal,
    this.paymentMethod,
  });

  @override
  pw.Widget build(pw.Context context) {
    return pw.Column(
      crossAxisAlignment: pw.CrossAxisAlignment.center,
      children: [
        // Grand Total
        pw.Container(
          padding: const pw.EdgeInsets.symmetric(vertical: 8),
          decoration: const pw.BoxDecoration(
            border: pw.Border(
              top: pw.BorderSide(width: 2),
              bottom: pw.BorderSide(width: 2),
            ),
          ),
          child: pw.Text(
            '${AppStrings.grandTotal} : ${grandTotal.toStringAsFixed(2)}',
            style: pw.TextStyle(
              fontSize: 16,
              fontWeight: pw.FontWeight.bold,
            ),
          ),
        ),
        pw.SizedBox(height: 8),

        // Payment Mode
        pw.Text(
          AppStrings.paymentMethod,
          style: pw.TextStyle(
            fontSize: 11,
            fontWeight: pw.FontWeight.bold,
          ),
        ),
        pw.Text(
          '${paymentMethod?.capitalizeFirstLetter() ?? AppStrings.cash}: ${grandTotal.toStringAsFixed(2)}',
          style: const pw.TextStyle(fontSize: 10),
        ),
        pw.SizedBox(height: 12),

        // Footer
        pw.Text(
          AppStrings.poweredByJarro,
          style: const pw.TextStyle(fontSize: 9),
        ),
      ],
    );
  }
}
