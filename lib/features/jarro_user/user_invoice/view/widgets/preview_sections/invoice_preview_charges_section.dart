import 'package:vfoods/core/helpers/exports.dart';
import 'package:vfoods/core/models/response_model/invoice/user_invoice_details_response.dart'
    as invoice_model;

/// Charges section: discount, subtotal, taxes, service charge, table charge + grand total
class InvoicePreviewChargesSection extends StatelessWidget {
  final invoice_model.Charges? charges;

  const InvoicePreviewChargesSection({super.key, required this.charges});

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        // Charges — right aligned
        Column(
          crossAxisAlignment: CrossAxisAlignment.end,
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
        const SizedBox(height: 10),

        // Grand Total with border
        Container(
          padding: const EdgeInsets.symmetric(vertical: 6),
          decoration: const BoxDecoration(
            border: Border(
              top: BorderSide(width: 1.5),
              bottom: BorderSide(width: 1.5),
            ),
          ),
          child: Center(
            child: Text(
              '${AppStrings.grandTotal} ${AppStrings.colon} ${charges?.grandTotal?.toStringAsFixed(2) ?? '0.00'}',
              style: const TextStyle(
                fontSize: 15,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
        ),
        const SizedBox(height: 10),
      ],
    );
  }

  Widget _buildChargeRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 1.5),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.end,
        children: [
          SizedBox(
            width: 120,
            child: Text(
              label,
              style: const TextStyle(fontSize: 10),
              textAlign: TextAlign.right,
            ),
          ),
          const SizedBox(width: 12),
          SizedBox(
            width: 50,
            child: Text(
              value,
              style: const TextStyle(fontSize: 10),
              textAlign: TextAlign.right,
            ),
          ),
        ],
      ),
    );
  }
}
