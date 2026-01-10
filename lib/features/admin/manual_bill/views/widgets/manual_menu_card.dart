import 'package:vfoods/core/common/widgets/item_counter_button.dart';
import 'package:vfoods/core/helpers/exports.dart';
import 'package:vfoods/core/models/response_model/menu/common_menu_res.dart';
import 'package:vfoods/features/admin/manual_bill/controller/manual_bill_controller.dart';

class ManualMenuCard extends StatelessWidget {
  final MenuItem item;
  final ManualBillController controller;
  final double? width;

  const ManualMenuCard({
    required this.item,
    required this.controller,
    this.width,
    super.key,
  });

  @override
  Widget build(BuildContext context) {
    return Obx(() {
      final cartItem = controller.cart.firstWhereOrNull((c) => c.id == item.id);
      final qty = cartItem?.quantity ?? 0;

      final selectedVariant = cartItem?.variant ?? item.variants?.first;
      final price = selectedVariant?.price?.toInt() ?? 0;

      return Container(
        width: width ?? 180,
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: Colors.grey.shade300),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            SizedBox(
              height: 100,
              width: double.infinity,
              child: ClipRRect(
                borderRadius:
                    const BorderRadius.vertical(top: Radius.circular(14)),
                child: Image.network(
                  item.imageUrls?.isNotEmpty == true
                      ? "${AppConstants.baseUrl}/${item.imageUrls!.first}"
                      : AppStrings.foodImageUrl,
                  fit: BoxFit.cover,
                  errorBuilder: (context, error, stackTrace) {
                    return Container(
                      color: Colors.grey.shade200,
                      child: const Icon(Icons.restaurant,
                          size: 40, color: Colors.grey),
                    );
                  },
                ),
              ),
            ),

            /// TEXT + VARIANT + COUNTER
            Padding(
              padding: const EdgeInsets.all(8),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    item.name ?? "",
                    style: f14BoldBlack,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                  const SizedBox(height: 4),

                  // Variant Dropdown
                  if (item.variants != null && item.variants!.isNotEmpty)
                    GestureDetector(
                      onTap: () => controller.onVariantChipPressed(
                          item, selectedVariant),
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 6, vertical: 3),
                        decoration: BoxDecoration(
                          color: AppColors.primary.withOpacity(0.1),
                          borderRadius: BorderRadius.circular(6),
                          border: Border.all(
                              color: AppColors.primary.withOpacity(0.3)),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Text(
                              "₹$price",
                              style: f12BoldPrimary,
                            ),
                            const Text(
                              " / ",
                              style:
                                  TextStyle(fontSize: 10, color: Colors.grey),
                            ),
                            Flexible(
                              child: Text(
                                selectedVariant?.label ?? "",
                                style: const TextStyle(
                                    fontSize: 10, color: Colors.grey),
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                              ),
                            ),
                            const SizedBox(width: 2),
                            // Only show dropdown arrow if multiple variants
                            if (item.variants!.length > 1)
                              const Icon(
                                Icons.arrow_drop_down,
                                size: 16,
                                color: AppColors.primary,
                              ),
                          ],
                        ),
                      ),
                    ),

                  const SizedBox(
                      height:
                          10), // Replaced Spacer with fixed size or just space

                  qty == 0
                      ? _buildAddButton(
                          item) // Should be local or called from controller if it was just logic. But it's UI.
                      : Center(
                          child: SizedBox(
                            height: 32,
                            child: ItemCounterButton(
                              quantity: qty,
                              onIncrement: (_) => controller.addItem(item),
                              onDecrement: (_) => controller.decreaseItem(item),
                            ),
                          ),
                        )
                ],
              ),
            )
          ],
        ),
      );
    });
  }

  Widget _buildAddButton(MenuItem item) {
    return GestureDetector(
      onTap: () => controller.onAddButtonPressed(item),
      child: Container(
        height: 35,
        decoration: BoxDecoration(
          color: AppColors.primary,
          borderRadius: BorderRadius.circular(10),
        ),
        child: const Center(
          child: Text(
            "Add",
            style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
          ),
        ),
      ),
    );
  }
}
