import 'package:vfoods/core/helpers/exports.dart';
import 'package:vfoods/core/models/response_model/admin_order/create_invoice_response.dart';

class InvoiceReceiptPreview extends StatelessWidget {
  final Invoice? invoice;

  const InvoiceReceiptPreview({super.key, this.invoice});

  @override
  Widget build(BuildContext context) {
    if (invoice == null) {
      return const Center(child: Text('No invoice data'));
    }

    final authController = Get.find<AuthController>();
    final restaurantName =
        authController.restaurant.value?.name?.capitalizeFirstLetter() ?? '';
    final restaurantAddress = authController.restaurant.value?.address ?? '';
    final restaurantPhone = authController.restaurant.value?.phone ?? '';
    final restaurantEmail =
        authController.user.value?.email?.capitalizeFirstLetter() ?? '';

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
                  restaurantName.isNotEmpty
                      ? restaurantName.substring(0, 1).toUpperCase()
                      : 'R',
                  style: const TextStyle(
                    fontSize: 32,
                    fontWeight: FontWeight.bold,
                    color: Colors.white,
                  ),
                ),
              ),
            ),
            verticalSpace8,

            // Restaurant Name (Centered)
            Text(
              restaurantName,
              textAlign: TextAlign.center,
              style: const TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.bold,
              ),
            ),
            verticalSpace4,

            // Restaurant Details
            if (restaurantAddress.isNotEmpty)
              Text(
                restaurantAddress.replaceAll('\n', ', '),
                style: const TextStyle(fontSize: 9),
                textAlign: TextAlign.center,
              ),
            if (restaurantPhone.isNotEmpty)
              Text(
                'Tel: $restaurantPhone',
                style: const TextStyle(fontSize: 9),
                textAlign: TextAlign.center,
              ),
            if (restaurantEmail.isNotEmpty)
              Text(
                'Email: $restaurantEmail',
                style: const TextStyle(fontSize: 9),
                textAlign: TextAlign.center,
              ),
            if (authController.paymentSettings.value?.gstNumber != null &&
                authController.paymentSettings.value!.gstNumber!.isNotEmpty)
              Text(
                'GST No: ${authController.paymentSettings.value!.gstNumber}',
                style: const TextStyle(fontSize: 9),
                textAlign: TextAlign.center,
              ),
            verticalSpace8,

            // INVOICE Header
            const Text(
              'INVOICE',
              style: TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.bold,
              ),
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
                      'Invoice: ${invoice!.id?.substring(0, 8) ?? 'N/A'}',
                      style: const TextStyle(fontSize: 9),
                    ),
                    Text(
                      'Name: ${invoice!.user?.name ?? 'Guest'}',
                      style: const TextStyle(fontSize: 9),
                    ),
                  ],
                ),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    Text(
                      Helpers.format(DateTime.now(),
                          pattern: 'dd-MM-yyyy hh:mm a'),
                      style: const TextStyle(fontSize: 9),
                    ),
                    Text(
                      'Mobile: ${invoice!.user?.mobile ?? 'N/A'}',
                      style: const TextStyle(fontSize: 9),
                    ),
                  ],
                ),
              ],
            ),
            verticalSpace8,

            // Table Header
            Container(
              padding: const EdgeInsets.symmetric(vertical: 4),
              decoration: const BoxDecoration(
                border: Border(
                  top: BorderSide(width: 1),
                  bottom: BorderSide(width: 1),
                ),
              ),
              child: const Row(
                children: [
                  Expanded(
                    flex: 4,
                    child: Text(
                      'ITEM',
                      style: TextStyle(
                        fontSize: 10,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                  Expanded(
                    flex: 1,
                    child: Text(
                      'QTY',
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
                      'RATE',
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
                      'TOTAL',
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

            // Items - Merge duplicates before displaying
            ...(_mergeDuplicateInvoiceItems(invoice!.items ?? []).map((item) {
              final qty = item.quantity ?? 0;
              final rate = item.priceAtOrderTime ?? 0;
              final total = qty * rate;

              return Padding(
                padding: const EdgeInsets.symmetric(vertical: 3),
                child: Row(
                  children: [
                    Expanded(
                      flex: 4,
                      child: Text(
                        item.name ?? '',
                        style: const TextStyle(fontSize: 10),
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                    Expanded(
                      flex: 1,
                      child: Text(
                        '$qty',
                        textAlign: TextAlign.center,
                        style: const TextStyle(fontSize: 10),
                      ),
                    ),
                    Expanded(
                      flex: 2,
                      child: Text(
                        rate.toStringAsFixed(0),
                        textAlign: TextAlign.right,
                        style: const TextStyle(fontSize: 10),
                      ),
                    ),
                    Expanded(
                      flex: 2,
                      child: Text(
                        total.toStringAsFixed(0),
                        textAlign: TextAlign.right,
                        style: const TextStyle(fontSize: 10),
                      ),
                    ),
                  ],
                ),
              );
            })),

            verticalSpace5,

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
                      '${_mergeDuplicateInvoiceItems(invoice!.items ?? []).fold<int>(0, (sum, item) => sum + (item.quantity ?? 0).toInt())}',
                      textAlign: TextAlign.center,
                      style: const TextStyle(
                        fontSize: 11,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                  const Expanded(flex: 2, child: SizedBox()),
                  Expanded(
                    flex: 2,
                    child: Text(
                      invoice!.charges?.subTotal?.toStringAsFixed(0) ?? '0',
                      textAlign: TextAlign.right,
                      style: const TextStyle(
                        fontSize: 11,
                        fontWeight: FontWeight.bold,
                      ),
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
                  _buildChargeRowWidget('Sub Total:',
                      invoice!.charges?.subTotal?.toStringAsFixed(2) ?? '0.00'),
                  // Discount
                  if (invoice!.charges?.discount != null &&
                      invoice!.charges!.discount! > 0)
                    _buildChargeRowWidget('Discount:',
                        '-${invoice!.charges!.discount!.toStringAsFixed(2)}'),
                  // Applied Charges
                  if (invoice!.charges?.appliedCharges != null)
                    ...invoice!.charges!.appliedCharges!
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
                'Grand Total : ${invoice!.charges?.grandTotal?.toStringAsFixed(2) ?? '0.00'}',
                style: const TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
            verticalSpace8,

            // Payment Mode
            const Text(
              'Payment Mode',
              style: TextStyle(
                fontSize: 11,
                fontWeight: FontWeight.bold,
              ),
            ),
            Text(
              '${invoice!.payment?.method?.capitalizeFirstLetter() ?? 'Cash'}: ${invoice!.charges?.grandTotal?.toStringAsFixed(2) ?? '0.00'}',
              style: const TextStyle(fontSize: 10),
            ),
            verticalSpace12,

            // Footer
            const Text(
              'Powered by Jarro',
              style: TextStyle(fontSize: 9),
            ),
          ],
        ),
      ),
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
              style: const TextStyle(fontSize: 10),
              textAlign: TextAlign.right,
            ),
          ),
          verticalSpace8,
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

  // Helper function to merge duplicate items (same name, variant, price)
  List<Item> _mergeDuplicateInvoiceItems(List<Item> items) {
    if (items.isEmpty) return items;

    Map<String, Item> mergedMap = {};

    for (var item in items) {
      // Create unique key based on name, variant, and price
      final key = '${item.name}_${item.variantLabel}_${item.priceAtOrderTime}';

      if (mergedMap.containsKey(key)) {
        // Item already exists, add quantities
        final existing = mergedMap[key]!;
        final newQuantity = (existing.quantity ?? 0) + (item.quantity ?? 0);

        // Create updated item with combined quantity
        mergedMap[key] = Item(
          name: existing.name,
          variantLabel: existing.variantLabel,
          quantity: newQuantity,
          priceAtOrderTime: existing.priceAtOrderTime,
          total: newQuantity * (existing.priceAtOrderTime ?? 0),
        );
      } else {
        // New item, add to map
        mergedMap[key] = item;
      }
    }

    return mergedMap.values.toList();
  }
}
