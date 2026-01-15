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
      // Check cart using both ID and variant to support multiple variants of same item
      // Safely get first variant, or null if list is empty/null
      final firstVariant =
          (item.variants?.isNotEmpty == true) ? item.variants!.first : null;
      final variantLabel = firstVariant?.label;

      final cartItem = controller.cart.firstWhereOrNull(
        (c) => c.id == item.id && c.variant?.label == variantLabel,
      );
      final qty = cartItem?.quantity ?? 0;

      final selectedVariant = cartItem?.variant ?? firstVariant;
      final price = selectedVariant?.price?.toInt() ?? 0;

      return HoverWidget(
        builder: (isHovered) {
          return AnimatedContainer(
            duration: const Duration(milliseconds: 200),
            curve: Curves.easeOut,
            transform: isHovered
                ? (Matrix4.identity()..translate(0.0, -5.0, 0.0))
                : Matrix4.identity(),
            width: width ?? 180,
            decoration: BoxDecoration(
              color: AppColors.white,
              borderRadius: BorderRadius.circular(14),
              border: Border.all(
                  color: isHovered
                      ? AppColors.primary
                      : AppColors.grey300), // Highlight border on hover
              boxShadow: isHovered
                  ? [
                      BoxShadow(
                        color: AppColors.primary.withOpacity(0.15),
                        blurRadius: 15,
                        offset: const Offset(0, 10),
                      ),
                    ]
                  : [
                      BoxShadow(
                        color: Colors.black.withOpacity(0.05),
                        blurRadius: 5,
                        offset: const Offset(0, 2),
                      ),
                    ],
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
                          ? item.imageUrls!.first
                          : AppStrings.foodImageUrl,
                      fit: BoxFit.cover,
                      errorBuilder: (context, error, stackTrace) {
                        return Container(
                          color: AppColors.grey200,
                          child: const Icon(Icons.restaurant,
                              size: 40, color: AppColors.grey),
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
                      verticalSpace4,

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
                                const Text(" / ", style: f10RegularGrey),
                                Flexible(
                                  child: Text(
                                    selectedVariant?.label!
                                            .capitalizeFirstLetter() ??
                                        "",
                                    style: f10RegularGrey,
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                  ),
                                ),
                                horizontalSpace2,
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

                      verticalSpace10,

                      qty == 0
                          ? _buildAddButton(item)
                          : Center(
                              child: SizedBox(
                                height: 32,
                                child: ItemCounterButton(
                                  quantity: qty,
                                  onIncrement: (_) => controller.addItem(item),
                                  onDecrement: (_) =>
                                      controller.decreaseItem(item),
                                ),
                              ),
                            )
                    ],
                  ),
                )
              ],
            ),
          );
        },
      );
    });
  }

  Widget _buildAddButton(MenuItem item) {
    return HoverWidget(
      onTap: () => controller.onAddButtonPressed(item),
      builder: (isHovered) {
        return AnimatedContainer(
          duration: const Duration(milliseconds: 200),
          height: 35,
          transform: isHovered
              ? (Matrix4.identity()..scale(1.05))
              : Matrix4.identity(),
          decoration: BoxDecoration(
            color: isHovered ? AppColors.primary : AppColors.primary,
            borderRadius: BorderRadius.circular(10),
            boxShadow: isHovered
                ? [
                    BoxShadow(
                      color: AppColors.primary.withOpacity(0.4),
                      blurRadius: 8,
                      offset: const Offset(0, 4),
                    )
                  ]
                : [],
          ),
          child: const Center(
            child: Text(
              AppStrings.add,
              style: f14BoldWhite,
            ),
          ),
        );
      },
    );
  }
}
