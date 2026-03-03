import 'package:vfoods/core/helpers/exports.dart';
import 'package:vfoods/core/models/response_model/invoice/user_invoice_details_response.dart'
    as invoice_model;

/// Customer info row: name, invoice id, mobile, date
class InvoicePreviewMetaRow extends StatelessWidget {
  final invoice_model.Data invoice;

  const InvoicePreviewMetaRow({super.key, required this.invoice});

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  '${AppStrings.keyName}${AppStrings.colon} ${invoice.customer?.name ?? AppStrings.guest}',
                  style: const TextStyle(fontSize: 9),
                ),
                Text(
                  'Invoice${AppStrings.colon} ${invoice.invoiceId?.substring(0, 8) ?? AppStrings.na}',
                  style: const TextStyle(fontSize: 9),
                ),
              ],
            ),
            Column(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Text(
                  '${AppStrings.mobile}${AppStrings.colon} ${invoice.customer?.mobile ?? AppStrings.na}',
                  style: const TextStyle(fontSize: 9),
                ),
                Text(
                  Helpers.format(invoice.invoiceDate,
                      pattern: AppStrings.dateTimeFormat),
                  style: const TextStyle(fontSize: 9),
                ),
              ],
            ),
          ],
        ),
        const SizedBox(height: 8),
      ],
    );
  }
}
