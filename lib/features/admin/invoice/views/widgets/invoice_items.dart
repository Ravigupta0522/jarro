import 'package:vfoods/core/helpers/exports.dart';
import 'package:vfoods/features/admin/invoice/controller/admin_invoice_controller.dart';

class CreateInvoiceItems extends GetView<AdminInvoiceController> {
  const CreateInvoiceItems({super.key});

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        border: Border.all(color: Colors.grey.shade200),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _itemsHeader(),
          _itemsList(),
        ],
      ),
    );
  }

  Widget _itemsHeader() {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 16),
      decoration: const BoxDecoration(
        color: AppColors.grey100,
        borderRadius: BorderRadius.only(
          topLeft: Radius.circular(12),
          topRight: Radius.circular(12),
        ),
      ),
      child: const Row(
        children: [
          Expanded(
            flex: 3,
            child: Text('Menu Items', style: f14BoldBlack),
          ),
          Expanded(
            flex: 2,
            child: Text('Variants', style: f14BoldBlack),
          ),
          Expanded(
            flex: 1,
            child:
                Text('Qty', style: f14BoldBlack, textAlign: TextAlign.center),
          ),
          Expanded(
            flex: 2,
            child:
                Text('Price', style: f14BoldBlack, textAlign: TextAlign.right),
          ),
        ],
      ),
    );
  }

  Widget _itemsList() {
    final items = controller.order?.items;
    if (items == null || items.isEmpty) return const SizedBox();

    return ListView.separated(
      itemCount: items.length,
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      separatorBuilder: (_, __) =>
          Divider(color: Colors.grey.shade200, height: 1),
      itemBuilder: (context, index) {
        final item = items[index];
        final quantity = controller.itemQtyCtrls[index].text;
        final price = controller.itemPriceCtrls[index].text;

        return Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
          child: Row(
            children: [
              Expanded(
                flex: 3,
                child: Text(
                  item.menuItemId?.name?.capitalizeFirstLetter() ??
                      item.name?.capitalizeFirstLetter() ??
                      '',
                  style: const TextStyle(
                      fontSize: 14, fontWeight: FontWeight.w600),
                ),
              ),
              Expanded(
                flex: 2,
                child: Text(
                  item.variantLabel?.capitalizeFirstLetter() ?? '-',
                  style: const TextStyle(fontSize: 14, color: Colors.black54),
                ),
              ),
              Expanded(
                flex: 1,
                child: Text(
                  quantity,
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                      fontSize: 14, fontWeight: FontWeight.bold),
                ),
              ),
              Expanded(
                flex: 2,
                child: Text(
                  '₹$price',
                  textAlign: TextAlign.right,
                  style: const TextStyle(fontSize: 14),
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}
