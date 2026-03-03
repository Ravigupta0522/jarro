import 'package:pdf/widgets.dart' as pw;
import 'package:vfoods/core/helpers/exports.dart' hide FontWeight;
import 'package:vfoods/core/models/response_model/invoice/user_invoice_details_response.dart'
    as invoice_model;

/// Charges section: discount, subtotal, taxes, service charge, table charge + grand total
pw.Widget buildInvoiceChargesSection(invoice_model.Charges? charges) {
  return pw.Column(
    children: [
      // Charges — right aligned
      pw.Column(
        crossAxisAlignment: pw.CrossAxisAlignment.end,
        children: [
          if ((charges?.discount ?? 0) > 0)
            _buildChargeRow(
              '${AppStrings.discount} ${AppStrings.colon}',
              '-${charges?.discount?.toStringAsFixed(2) ?? '0.00'}',
            ),
          _buildChargeRow(
            '${AppStrings.subTotal} ${AppStrings.colon}',
            charges?.subTotal?.toStringAsFixed(2) ?? '0.00',
          ),
          ...?charges?.taxes
              ?.where((tax) => (tax.amount ?? 0) > 0)
              .map((tax) => _buildChargeRow(
                    '${tax.name} (${tax.percentage}${AppStrings.percentSymbol}) ${AppStrings.colon}',
                    tax.amount?.toStringAsFixed(2) ?? '0.00',
                  )),
          if ((charges?.serviceCharge ?? 0) > 0)
            _buildChargeRow(
              '${AppStrings.serviceCharge} ${AppStrings.colon}',
              charges?.serviceCharge?.toStringAsFixed(2) ?? '0.00',
            ),
          if ((charges?.tableCharge ?? 0) > 0)
            _buildChargeRow(
              '${AppStrings.tableCharge} ${AppStrings.colon}',
              charges?.tableCharge?.toStringAsFixed(2) ?? '0.00',
            ),
        ],
      ),
      pw.SizedBox(height: 10),

      // Grand Total
      pw.Container(
        padding: const pw.EdgeInsets.symmetric(vertical: 6),
        decoration: const pw.BoxDecoration(
          border: pw.Border(
            top: pw.BorderSide(width: 1.5),
            bottom: pw.BorderSide(width: 1.5),
          ),
        ),
        child: pw.Center(
          child: pw.Text(
            '${AppStrings.grandTotal} ${AppStrings.colon} ${charges?.grandTotal?.toStringAsFixed(2) ?? '0.00'}',
            style: pw.TextStyle(
              fontSize: 15,
              fontWeight: pw.FontWeight.bold,
            ),
          ),
        ),
      ),
      pw.SizedBox(height: 10),
    ],
  );
}

pw.Widget _buildChargeRow(String label, String value) {
  return pw.Padding(
    padding: const pw.EdgeInsets.symmetric(vertical: 1.5),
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
        pw.SizedBox(width: 12),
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
