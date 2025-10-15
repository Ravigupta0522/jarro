import 'package:vfoods/core/helpers/exports.dart';
import 'package:vfoods/core/models/response_model/invoice/user_invoice_details_response.dart';
import 'package:vfoods/features/jarro_user/user_widgets/user_common_appbar.dart';

class UserInvoicePreviewScreen extends StatelessWidget {
  final UserInvoiceDetailsResponse invoiceResponse;
  const UserInvoicePreviewScreen({super.key, required this.invoiceResponse});

  @override
  Widget build(BuildContext context) {
    final invoice = invoiceResponse.data;
    if (invoice == null) {
      return const Scaffold(
        appBar: UserCommonAppBar(title: 'Invoice Preview'),
        body: Center(child: Text('No invoice data found')),
      );
    }

    return Scaffold(
      appBar: const UserCommonAppBar(title: 'Invoice Preview'),
      backgroundColor: Colors.white,
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Card(
          color: Colors.white,
          shape:
              RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
          elevation: 2,
          child: Padding(
            padding: const EdgeInsets.all(18),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                /// Restaurant Logo, Name, Address (manual demo)
                Center(
                  child: Column(
                    children: [
                      // Hardcoded logo for demo (replace with actual field if available)
                      ClipOval(
                        child: Image.asset(
                          Assets.icons.logo.path,
                          height: 56,
                          width: 56,
                          fit: BoxFit.cover,
                        ),
                      ),
                      verticalSpace8,
                      Text(
                        invoice.restaurant?.name?.capitalizeFirstLetter() ?? '',
                        style: f20BoldBlack.copyWith(color: AppColors.primary),
                      ),
                      Text(
                        invoice.restaurant?.address?.capitalizeFirstLetter() ??
                            '',
                        style: f14RegularGrey,
                        textAlign: TextAlign.center,
                      ),
                    ],
                  ),
                ),
                verticalSpace10,
                const Divider(thickness: 1, color: AppColors.primary),

                /// Invoice Meta
                _buildInfoRow('Invoice ID:', invoice.invoiceId),
                _buildInfoRow('Customer:', invoice.customer?.name),
                _buildInfoRow('Mobile:', invoice.customer?.mobile),
                _buildInfoRow(
                  'Date:',
                  Helpers.format(invoice.invoiceDate, pattern: "dd MMM yyyy"),
                ),

                verticalSpace10,
                const Divider(),

                /// Items
                if (invoice.items != null && invoice.items!.isNotEmpty) ...[
                  verticalSpace5,
                  Row(
                    children: [
                      const SizedBox(
                          width: 24, child: Text('No.', style: f14BoldGrey)),
                      horizontalSpace5,
                      const Expanded(
                          flex: 5, child: Text('Item', style: f14BoldGrey)),
                      const Expanded(
                          flex: 2, child: Text('Qty', style: f14BoldGrey)),
                      const Expanded(
                          flex: 3,
                          child: Text('Price',
                              style: f14BoldGrey, textAlign: TextAlign.right)),
                      const Expanded(
                          flex: 3,
                          child: Text('Amount',
                              style: f14BoldGrey, textAlign: TextAlign.right)),
                    ],
                  ),
                  verticalSpace5,
                  ...invoice.items!.asMap().entries.map((entry) {
                    final idx = entry.key;
                    final item = entry.value;
                    return Padding(
                      padding: const EdgeInsets.symmetric(vertical: 3),
                      child: Row(
                        children: [
                          SizedBox(
                              width: 24,
                              child:
                                  Text('${idx + 1}.', style: f14RegularBlack)),
                          horizontalSpace5,
                          Expanded(
                              flex: 5,
                              child: Text(item.name ?? '',
                                  style: f14RegularBlack)),
                          Expanded(
                              flex: 2,
                              child: Text('${item.quantity ?? 1}',
                                  style: f14RegularBlack)),
                          Expanded(
                            flex: 3,
                            child: Text(
                              '₹${item.priceAtOrderTime?.toStringAsFixed(2) ?? '0.00'}',
                              style: f14RegularBlack,
                              textAlign: TextAlign.right,
                            ),
                          ),
                          Expanded(
                            flex: 3,
                            child: Text(
                              '₹${item.total?.toStringAsFixed(2) ?? '0.00'}',
                              style: f14BoldPrimary,
                              textAlign: TextAlign.right,
                            ),
                          ),
                        ],
                      ),
                    );
                  }),
                ],

                verticalSpace10,
                const Divider(),

                /// Charges Summary
                _buildInfoRow(
                    'Subtotal:', '₹${invoice.charges?.subTotal ?? 0}'),
                if (invoice.charges?.taxes != null)
                  ...invoice.charges!.taxes!.map((tax) => _buildInfoRow(
                      '${tax.name} (${tax.percentage}%)',
                      '₹${tax.amount ?? 0}')),
                _buildInfoRow('Service Charge:',
                    '₹${invoice.charges?.serviceCharge ?? 0}'),
                _buildInfoRow(
                    'Table Charge:', '₹${invoice.charges?.tableCharge ?? 0}'),
                _buildInfoRow(
                    'Discount:', '₹${invoice.charges?.discount ?? 0}'),

                const Divider(),

                /// Grand Total
                _buildInfoRow(
                  'Grand Total:',
                  '₹${invoice.charges?.grandTotal?.toStringAsFixed(2) ?? '0.00'}',
                  isHighlight: true,
                ),

                verticalSpace10,

                /// Payment Info
                _buildInfoRow(
                  'Payment:',
                  '${invoice.payment?.method?.capitalizeFirstLetter() ?? ''} - '
                      '${invoice.payment?.status?.capitalizeFirstLetter() ?? ''}',
                  isHighlight: true,
                ),

                verticalSpace10,
                const Divider(),

                /// Footer
                const Center(
                  child: Text(
                    'Thank you for your order!',
                    style: f16BoldPrimary,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  /// 🔹 Reusable Row Builder
  Widget _buildInfoRow(String label, String? value,
      {bool isHighlight = false}) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 3),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label, style: f14BoldBlack),
          Text(
            value ?? '',
            style: isHighlight ? f16BoldPrimary : f14RegularBlack,
          ),
        ],
      ),
    );
  }
}
