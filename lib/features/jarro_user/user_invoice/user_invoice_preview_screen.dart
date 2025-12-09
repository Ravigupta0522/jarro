import 'package:vfoods/core/helpers/exports.dart';
import 'package:vfoods/core/models/response_model/invoice/user_invoice_details_response.dart';
import 'package:vfoods/features/jarro_user/user_widgets/user_common_appbar.dart';
import 'package:vfoods/features/jarro_user/user_invoice/invoice_share_utils.dart';

class UserInvoicePreviewScreen extends StatelessWidget {
  final UserInvoiceDetailsResponse invoiceResponse;
  const UserInvoicePreviewScreen({super.key, required this.invoiceResponse});

  void _sharePdf(BuildContext context) async {
    await shareInvoicePdf(invoiceResponse);
  }

  @override
  Widget build(BuildContext context) {
    final invoice = invoiceResponse.data;
    if (invoice == null) {
      return AppScaffold(
        appBar: const UserCommonAppBar(title: AppStrings.invoicePreview),
        body: const Center(child: Text(AppStrings.noInvoiceFound)),
      );
    }

    return AppScaffold(
      appBar: const UserCommonAppBar(title: AppStrings.invoicePreview),
      backgroundColor: AppColors.white,
      body: Column(
        children: [
          Expanded(
            child: SingleChildScrollView(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 5),
              child: Card(
                color: AppColors.white,
                elevation: 4,
                margin: const EdgeInsets.only(top: 12, bottom: 4),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                  side: const BorderSide(color: AppColors.grey, width: 0.5),
                ),
                child: Padding(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      /// Restaurant Info
                      Center(
                        child: Column(
                          children: [
                            ClipOval(
                              child: Image.asset(
                                Assets.icons.logo.path,
                                height: 56,
                                width: 100,
                                fit: BoxFit.cover,
                              ),
                            ),
                            Text(
                              invoice.restaurant?.name
                                      ?.capitalizeFirstLetter() ??
                                  '',
                              style: f20BoldBlack.copyWith(
                                  color: AppColors.primary),
                            ),
                            Text(
                              (invoice.restaurant?.address ?? '')
                                  .replaceAll('\n', ' ')
                                  .capitalizeFirstLetter(),
                              style: f12RegularGrey,
                              textAlign: TextAlign.center,
                            ),
                          ],
                        ),
                      ),
                      verticalSpace10,
                      const Divider(thickness: 1, color: AppColors.primary),

                      /// Invoice Meta
                      _buildInfoRow(AppStrings.invoiceId, invoice.invoiceId),
                      _buildInfoRow(
                          AppStrings.customerName, invoice.customer?.name),
                      _buildInfoRow(
                          AppStrings.mobile, invoice.customer?.mobile),
                      _buildInfoRow(
                        AppStrings.date,
                        Helpers.format(invoice.invoiceDate,
                            pattern: "dd MMM yyyy"),
                      ),
                      verticalSpace10,
                      const Divider(),

                      /// Items
                      if (invoice.items != null &&
                          invoice.items!.isNotEmpty) ...[
                        verticalSpace5,
                        Row(
                          children: [
                            const SizedBox(
                                width: 24,
                                child: Text('No.', style: f14BoldGrey)),
                            horizontalSpace5,
                            const Expanded(
                                flex: 5,
                                child: Text('Item', style: f14BoldGrey)),
                            const Expanded(
                                flex: 2,
                                child: Text('Qty', style: f14BoldGrey)),
                            const Expanded(
                                flex: 3,
                                child: Text('Price',
                                    style: f14BoldGrey,
                                    textAlign: TextAlign.right)),
                            const Expanded(
                                flex: 3,
                                child: Text('Amount',
                                    style: f14BoldGrey,
                                    textAlign: TextAlign.right)),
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
                                    child: Text('${idx + 1}.',
                                        style: f14RegularBlack)),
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
                      _buildInfoRow(AppStrings.subTotal,
                          '₹${invoice.charges?.subTotal ?? 0}'),
                      if (invoice.charges?.taxes != null)
                        ...invoice.charges!.taxes!.map(
                          (tax) => _buildInfoRow(
                              '${tax.name} (${tax.percentage}%)',
                              '₹${tax.amount ?? 0}'),
                        ),
                      _buildInfoRow(AppStrings.serviceCharge,
                          '₹${invoice.charges?.serviceCharge ?? 0}'),
                      _buildInfoRow(AppStrings.tableCharge,
                          '₹${invoice.charges?.tableCharge ?? 0}'),
                      _buildInfoRow(AppStrings.discount,
                          '₹${invoice.charges?.discount ?? 0}'),
                      const Divider(),

                      /// Grand Total
                      _buildInfoRow(
                        AppStrings.grandTotal,
                        '₹${invoice.charges?.grandTotal?.toStringAsFixed(2) ?? '0.00'}',
                        isHighlight: true,
                      ),
                      verticalSpace10,

                      /// Payment Info
                      _buildInfoRow(
                        AppStrings.payment,
                        '${invoice.payment?.method?.capitalizeFirstLetter() ?? ''} - '
                        '${invoice.payment?.status?.capitalizeFirstLetter() ?? ''}',
                        isHighlight: true,
                      ),
                      verticalSpace10,
                      const Divider(),

                      /// Footer
                      const Center(
                        child: Text(
                          AppStrings.thankYou,
                          style: f16BoldPrimary,
                        ),
                      ),
                      verticalSpace5,
                      const Center(
                        child: Text(
                          AppStrings.poweredByJarro,
                          style: f12BoldBlack,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            child: Row(
              children: [
                Expanded(
                  child: PrimaryButton(
                    text: AppStrings.sharePdf,
                    rightIcon: Icons.picture_as_pdf,
                    backgroundColor: AppColors.primary,
                    foregroundColor: AppColors.white,
                    onPressed: () => _sharePdf(context),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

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
