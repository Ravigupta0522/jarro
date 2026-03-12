import 'package:vfoods/core/helpers/exports.dart';
import 'package:vfoods/core/models/response_model/admin_order/create_invoice_response.dart';

class ReceiptFooterSection extends StatelessWidget {
  final Invoice invoice;

  const ReceiptFooterSection({super.key, required this.invoice});

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        // Summary Row
        Container(
          decoration: const BoxDecoration(
            border: Border(
              top: BorderSide(width: 1, color: Colors.grey),
            ),
          ),
          padding: const EdgeInsets.symmetric(vertical: 4),
          child: Row(
            children: [
              const Expanded(flex: 4, child: SizedBox()),
              Expanded(
                flex: 1,
                child: Text(
                  '${(invoice.items ?? []).fold<int>(0, (sum, item) => sum + (item.quantity ?? 0).toInt())}',
                  textAlign: TextAlign.center,
                  style: f11BoldBlack,
                ),
              ),
              const Expanded(flex: 2, child: SizedBox()),
              Expanded(
                flex: 2,
                child: Text(
                  invoice.charges?.subTotal?.toStringAsFixed(0) ?? '0',
                  textAlign: TextAlign.right,
                  style: f11BoldBlack,
                ),
              ),
            ],
          ),
        ),

        verticalSpace5,

        // Charges Section
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              // Sub Total
              _buildChargeRowWidget('${AppStrings.subTotal.tr}:',
                  invoice.charges?.subTotal?.toStringAsFixed(2) ?? '0.00'),
              // Discount
              if (invoice.charges?.discount != null &&
                  invoice.charges!.discount! > 0)
                _buildChargeRowWidget('${AppStrings.discount.tr}:',
                    '-${invoice.charges!.discount!.toStringAsFixed(2)}'),
              // Applied Charges
              if (invoice.charges?.appliedCharges != null)
                ...invoice.charges!.appliedCharges!
                    .where((charge) => (charge.amount ?? 0) > 0)
                    .map(
                  (charge) {
                    String label = charge.name ?? '';
                    if (charge.type == 'percentage') {
                      label += ' (${charge.value}%)';
                    }
                    return _buildChargeRowWidget(
                      '$label:',
                      charge.amount?.toStringAsFixed(2) ?? '0.00',
                    );
                  },
                ),
            ],
          ),
        ),
        verticalSpace8,

        // Grand Total
        Container(
          padding: const EdgeInsets.symmetric(vertical: 8),
          decoration: const BoxDecoration(
            border: Border(
              top: BorderSide(width: 2),
              bottom: BorderSide(width: 2),
            ),
          ),
          child: Text(
            '${AppStrings.grandTotal.tr} : ${invoice.charges?.grandTotal?.toStringAsFixed(2) ?? '0.00'}',
            style: f16BoldBlack,
          ),
        ),
        verticalSpace8,

        // Payment Mode
        Text(
          AppStrings.paymentMethod.tr,
          style: f11BoldBlack,
        ),
        Text(
          '${invoice.payment?.method?.capitalizeFirstLetter() ?? AppStrings.cash.tr}: ${invoice.charges?.grandTotal?.toStringAsFixed(2) ?? '0.00'}',
          style: f10RegularBlack,
        ),
        verticalSpace12,

        // Footer
        Text(
          AppStrings.poweredByJarro.tr,
          style: f9RegularBlack,
        ),
      ],
    );
  }

  Widget _buildChargeRowWidget(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 2, horizontal: 8),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.end,
        children: [
          SizedBox(
            width: 120,
            child: Text(
              label,
              style: f10RegularBlack,
              textAlign: TextAlign.right,
            ),
          ),
          verticalSpace8,
          SizedBox(
            width: 50,
            child: Text(
              value,
              style: f10RegularBlack,
              textAlign: TextAlign.right,
            ),
          ),
        ],
      ),
    );
  }
}
