import 'package:pdf/widgets.dart' as pw;
import 'package:vfoods/core/helpers/app_strings.dart';
import 'package:vfoods/core/models/response_model/admin_order/create_invoice_response.dart';

class PdfChargesSection extends pw.StatelessWidget {
  final Charges? charges;

  PdfChargesSection({required this.charges});

  @override
  pw.Widget build(pw.Context context) {
    if (charges == null) return pw.SizedBox();

    return pw.Container(
      padding: const pw.EdgeInsets.symmetric(horizontal: 0),
      child: pw.Column(
        crossAxisAlignment: pw.CrossAxisAlignment.end,
        children: [
          // Sub Total
          _buildChargeRow('${AppStrings.subTotal}:',
              charges?.subTotal?.toStringAsFixed(2) ?? '0.00'),
          // Discount
          if (charges?.discount != null && charges!.discount! > 0)
            _buildChargeRow('${AppStrings.discount}:',
                '-${charges!.discount!.toStringAsFixed(2)}'),
          // Applied Charges (CGST, SGST, Service Charge, etc.)
          if (charges?.appliedCharges != null)
            ...charges!.appliedCharges!
                .where((charge) => (charge.amount ?? 0) > 0)
                .map(
              (charge) {
                String label = charge.name ?? '';
                if (charge.type == 'percentage') {
                  label += ' (${charge.value}%)';
                }
                return _buildChargeRow(
                  '$label:',
                  charge.amount?.toStringAsFixed(2) ?? '0.00',
                );
              },
            ),
        ],
      ),
    );
  }

  pw.Widget _buildChargeRow(String label, String value) {
    return pw.Padding(
      padding: const pw.EdgeInsets.symmetric(vertical: 2, horizontal: 8),
      child: pw.Row(
        mainAxisAlignment: pw.MainAxisAlignment.end,
        children: [
          pw.Container(
            width: 120,
            child: pw.Text(
              label,
              style: const pw.TextStyle(fontSize: 10),
              textAlign: pw.TextAlign.right,
            ),
          ),
          pw.SizedBox(width: 8),
          pw.Container(
            width: 50,
            child: pw.Text(
              value,
              style: const pw.TextStyle(fontSize: 10),
              textAlign: pw.TextAlign.right,
            ),
          ),
        ],
      ),
    );
  }
}
