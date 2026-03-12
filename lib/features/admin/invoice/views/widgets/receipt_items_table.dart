import 'package:vfoods/core/helpers/exports.dart';
import 'package:vfoods/core/models/response_model/admin_order/create_invoice_response.dart';

class ReceiptItemsTable extends StatelessWidget {
  final Invoice invoice;

  const ReceiptItemsTable({super.key, required this.invoice});

  @override
  Widget build(BuildContext context) {
    final mergedItems = _mergeDuplicateInvoiceItems(invoice.items ?? []);

    return Column(
      children: [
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
                  AppStrings.item.tr.toUpperCase(),
                  style: f10BoldBlack,
                ),
              ),
              Expanded(
                flex: 1,
                child: Text(
                  AppStrings.qty.tr.toUpperCase(),
                  textAlign: TextAlign.center,
                  style: f10BoldBlack,
                ),
              ),
              Expanded(
                flex: 2,
                child: Text(
                  AppStrings.rate.tr.toUpperCase(),
                  textAlign: TextAlign.right,
                  style: f10BoldBlack,
                ),
              ),
              Expanded(
                flex: 2,
                child: Text(
                  AppStrings.total.tr.toUpperCase(),
                  textAlign: TextAlign.right,
                  style: f10BoldBlack,
                ),
              ),
            ],
          ),
        ),

        // Items
        ...mergedItems.map((item) {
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
                    style: f10RegularBlack,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
                Expanded(
                  flex: 1,
                  child: Text(
                    '$qty',
                    textAlign: TextAlign.center,
                    style: f10RegularBlack,
                  ),
                ),
                Expanded(
                  flex: 2,
                  child: Text(
                    rate.toStringAsFixed(0),
                    textAlign: TextAlign.right,
                    style: f10RegularBlack,
                  ),
                ),
                Expanded(
                  flex: 2,
                  child: Text(
                    total.toStringAsFixed(0),
                    textAlign: TextAlign.right,
                    style: f10RegularBlack,
                  ),
                ),
              ],
            ),
          );
        }),
        verticalSpace5,
      ],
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
