import 'package:vfoods/core/helpers/exports.dart';
import 'package:vfoods/core/models/response_model/invoice/user_invoice_details_response.dart'
    as invoice_model;

class InvoicePreviewWidget extends StatelessWidget {
  final invoice_model.Data invoice;

  const InvoicePreviewWidget({super.key, required this.invoice});

  @override
  Widget build(BuildContext context) {
    final restaurantName =
        invoice.restaurant?.name ?? AppStrings.defaultRestaurantName.tr;
    final restaurantAddress = invoice.restaurant?.address ?? '';
    final restaurantPhone = invoice.restaurant?.phone ?? '';

    return Container(
      color: Colors.white,
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            // Logo Circle
            Container(
              width: 60,
              height: 60,
              decoration: const BoxDecoration(
                color: Colors.grey,
                shape: BoxShape.circle,
              ),
              child: Center(
                child: Text(
                  restaurantName.substring(0, 1).toUpperCase(),
                  style: const TextStyle(
                    fontSize: 32,
                    fontWeight: FontWeight.bold,
                    color: Colors.white,
                  ),
                ),
              ),
            ),
            const SizedBox(height: 8),

            // Restaurant Name
            Center(
              child: Text(
                restaurantName,
                textAlign: TextAlign.center,
                style: const TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
            const SizedBox(height: 4),

            // Restaurant Details
            Text(
              restaurantAddress.replaceAll('\n', ', '),
              style: const TextStyle(fontSize: 9),
              textAlign: TextAlign.center,
            ),
            if (restaurantPhone.isNotEmpty)
              Text(
                '${AppStrings.tel.tr}${AppStrings.colon.tr} $restaurantPhone',
                style: const TextStyle(fontSize: 9),
              ),
            const SizedBox(height: 8),

            // INVOICE Header
            Text(
              AppStrings.invoiceHeader.tr,
              style: TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 8),

            // Invoice Details Row
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      '${AppStrings.keyName.tr}${AppStrings.colon.tr} ${invoice.customer?.name ?? AppStrings.guest.tr}',
                      style: const TextStyle(fontSize: 9),
                    ),
                    Text(
                      'Invoice${AppStrings.colon.tr} ${invoice.invoiceId?.substring(0, 8) ?? AppStrings.na.tr}',
                      style: const TextStyle(fontSize: 9),
                    ),
                  ],
                ),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    Text(
                      '${AppStrings.mobile.tr}${AppStrings.colon.tr} ${invoice.customer?.mobile ?? AppStrings.na.tr}',
                      style: const TextStyle(fontSize: 9),
                    ),
                    Text(
                      Helpers.format(invoice.invoiceDate,
                          pattern: AppStrings.dateTimeFormat.tr),
                      style: const TextStyle(fontSize: 9),
                    ),
                  ],
                ),
              ],
            ),
            const SizedBox(height: 8),

            // Table Header
            Container(
              padding: const EdgeInsets.symmetric(vertical: 4),
              decoration: const BoxDecoration(
                border: Border(
                  top: BorderSide(width: 1),
                  bottom: BorderSide(width: 1),
                ),
              ),
              child: Row(
                children: [
                  Expanded(
                    flex: 4,
                    child: Text(
                      AppStrings.itemUpper.tr,
                      style: TextStyle(
                        fontSize: 10,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                  Expanded(
                    flex: 1,
                    child: Text(
                      AppStrings.qtyUpper.tr,
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        fontSize: 10,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                  Expanded(
                    flex: 2,
                    child: Text(
                      AppStrings.rateUpper.tr,
                      textAlign: TextAlign.right,
                      style: TextStyle(
                        fontSize: 10,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                  Expanded(
                    flex: 2,
                    child: Text(
                      AppStrings.totalUpper.tr,
                      textAlign: TextAlign.right,
                      style: TextStyle(
                        fontSize: 10,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                ],
              ),
            ),

            // Items
            ...((invoice.items ?? []).map((item) {
              return Padding(
                padding: const EdgeInsets.symmetric(vertical: 3),
                child: Row(
                  children: [
                    Expanded(
                      flex: 4,
                      child: Text(
                        item.name ?? '',
                        style: const TextStyle(fontSize: 10),
                      ),
                    ),
                    Expanded(
                      flex: 1,
                      child: Text(
                        '${item.quantity ?? 0}',
                        textAlign: TextAlign.center,
                        style: const TextStyle(fontSize: 10),
                      ),
                    ),
                    Expanded(
                      flex: 2,
                      child: Text(
                        '${item.priceAtOrderTime ?? 0}',
                        textAlign: TextAlign.right,
                        style: const TextStyle(fontSize: 10),
                      ),
                    ),
                    Expanded(
                      flex: 2,
                      child: Text(
                        '${item.total ?? 0}',
                        textAlign: TextAlign.right,
                        style: const TextStyle(fontSize: 10),
                      ),
                    ),
                  ],
                ),
              );
            })),

            const SizedBox(height: 8),

            // Divider line
            Container(
              height: 1,
              color: Colors.grey,
            ),
            const SizedBox(height: 6),

            Row(
              children: [
                const Expanded(
                  flex: 4,
                  child: SizedBox(),
                ),
                // Total Quantity under QTY column
                Expanded(
                  flex: 1,
                  child: Text(
                    '${invoice.items?.fold<num>(0, (sum, item) => sum + (item.quantity ?? 0)) ?? 0}',
                    textAlign: TextAlign.center,
                    style: const TextStyle(
                      fontSize: 11,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
                // Empty space for RATE column
                const Expanded(
                  flex: 2,
                  child: SizedBox(),
                ),
                // Total Amount under TOTAL column
                Expanded(
                  flex: 2,
                  child: Text(
                    '${invoice.items?.fold<num>(0, (sum, item) => sum + (item.total ?? 0)) ?? 0}',
                    textAlign: TextAlign.right,
                    style: const TextStyle(
                      fontSize: 11,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 10),

            // Charges Section - Right aligned
            Column(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                if ((invoice.charges?.discount ?? 0) > 0)
                  _buildChargeRowWidget(
                    '${AppStrings.discount.tr} ${AppStrings.colon.tr}',
                    '-${invoice.charges?.discount?.toStringAsFixed(2) ?? '0.00'}',
                  ),
                _buildChargeRowWidget(
                  '${AppStrings.subTotal.tr} ${AppStrings.colon.tr}',
                  invoice.charges?.subTotal?.toStringAsFixed(2) ?? '0.00',
                ),
                ...?invoice.charges?.taxes?.map(
                  (tax) => _buildChargeRowWidget(
                    '${tax.name} (${tax.percentage}${AppStrings.percentSymbol.tr}) ${AppStrings.colon.tr}',
                    tax.amount?.toStringAsFixed(2) ?? '0.00',
                  ),
                ),
                if ((invoice.charges?.serviceCharge ?? 0) > 0)
                  _buildChargeRowWidget(
                    '${AppStrings.serviceCharge.tr} ${AppStrings.colon.tr}',
                    invoice.charges?.serviceCharge?.toStringAsFixed(2) ??
                        '0.00',
                  ),
                if ((invoice.charges?.tableCharge ?? 0) > 0)
                  _buildChargeRowWidget(
                    '${AppStrings.tableCharge.tr} ${AppStrings.colon.tr}',
                    invoice.charges?.tableCharge?.toStringAsFixed(2) ?? '0.00',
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
                  '${AppStrings.grandTotal.tr} ${AppStrings.colon.tr} ${invoice.charges?.grandTotal?.toStringAsFixed(2) ?? '0.00'}',
                  style: const TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ),
            const SizedBox(height: 10),

            // Payment Mode
            Center(
              child: Text(
                AppStrings.paymentMode.tr,
                style: TextStyle(
                  fontSize: 11,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
            const SizedBox(height: 4),
            Center(
              child: Text(
                '${invoice.payment?.method?.capitalizeFirstLetter() ?? AppStrings.cash.tr} : ${invoice.charges?.grandTotal?.toStringAsFixed(2) ?? '0.00'}',
                style: const TextStyle(fontSize: 10),
              ),
            ),
            const SizedBox(height: 14),

            // Footer
            Center(
              child: Text(
                AppStrings.thankYouVisitAgain.tr,
                style: TextStyle(
                  fontSize: 11,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
            const SizedBox(height: 4),
            Center(
              child: Text(
                AppStrings.poweredByJarro.tr,
                style: TextStyle(fontSize: 9),
              ),
            ),
          ],
        ),
      ),
    );
  }

  // Helper for Flutter widget charge rows
  Widget _buildChargeRowWidget(String label, String value) {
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
