import 'package:vfoods/core/helpers/exports.dart';
import 'package:vfoods/core/models/response_model/admin_order/create_invoice_response.dart';

class ReceiptInfo extends StatelessWidget {
  final Invoice invoice;

  const ReceiptInfo({super.key, required this.invoice});

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        // INVOICE Header
        Text(
          AppStrings.invoiceHeader.tr,
          style: f14BoldBlack,
        ),
        verticalSpace8,

        // Invoice Details Row
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  '${AppStrings.invoiceNumber.tr}: ${invoice.id?.substring(0, 8) ?? 'N/A'}',
                  style: f9RegularBlack,
                ),
                Text(
                  '${AppStrings.name.tr}: ${invoice.user?.name ?? 'Guest'}',
                  style: f9RegularBlack,
                ),
              ],
            ),
            Column(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Text(
                  Helpers.format(DateTime.now(), pattern: 'dd-MM-yyyy hh:mm a'),
                  style: f9RegularBlack,
                ),
                Text(
                  '${AppStrings.mobile.tr}: ${invoice.user?.mobile ?? 'N/A'}',
                  style: f9RegularBlack,
                ),
              ],
            ),
          ],
        ),
        verticalSpace8,
      ],
    );
  }
}
