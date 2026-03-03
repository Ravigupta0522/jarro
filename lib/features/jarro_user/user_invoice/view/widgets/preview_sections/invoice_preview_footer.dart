import 'package:vfoods/core/helpers/exports.dart';
import 'package:vfoods/core/models/response_model/invoice/user_invoice_details_response.dart'
    as invoice_model;

/// Payment mode + thank you footer
class InvoicePreviewFooter extends StatelessWidget {
  final invoice_model.Data invoice;

  const InvoicePreviewFooter({super.key, required this.invoice});

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        const Center(
          child: Text(
            AppStrings.paymentMode,
            style: TextStyle(
              fontSize: 11,
              fontWeight: FontWeight.bold,
            ),
          ),
        ),
        const SizedBox(height: 4),
        Center(
          child: Text(
            '${invoice.payment?.method?.capitalizeFirstLetter() ?? AppStrings.cash} : ${invoice.charges?.grandTotal?.toStringAsFixed(2) ?? '0.00'}',
            style: const TextStyle(fontSize: 10),
          ),
        ),
        const SizedBox(height: 14),
        const Center(
          child: Text(
            AppStrings.thankYouVisitAgain,
            style: TextStyle(
              fontSize: 11,
              fontWeight: FontWeight.bold,
            ),
          ),
        ),
        const SizedBox(height: 4),
        const Center(
          child: Text(
            AppStrings.poweredByJarro,
            style: TextStyle(fontSize: 9),
          ),
        ),
      ],
    );
  }
}
