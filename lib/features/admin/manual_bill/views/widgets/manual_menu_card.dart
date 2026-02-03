import 'package:vfoods/core/helpers/exports.dart';
import 'package:vfoods/core/models/response_model/menu/common_menu_res.dart';
import 'package:vfoods/features/admin/manual_bill/controller/manual_bill_controller.dart';
import 'package:vfoods/features/admin/manual_bill/views/widgets/menu_card/menu_card_add_button.dart';
import 'package:vfoods/features/admin/manual_bill/views/widgets/menu_card/menu_card_image.dart';
import 'package:vfoods/features/admin/manual_bill/views/widgets/menu_card/menu_card_variant_selector.dart';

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

      // Determine variant to display: Active -> Cart -> Default
      MenuVariants? selectedVariant = controller.activeVariants[item.id ?? ""];

      if (selectedVariant == null) {
        final anyCartItem =
            controller.cart.firstWhereOrNull((c) => c.id == item.id);
        selectedVariant = anyCartItem?.variant ?? firstVariant;
      }

      final cartItem = controller.cart.firstWhereOrNull(
        (c) => c.id == item.id && c.variant?.label == selectedVariant?.label,
      );
      final qty = cartItem?.quantity ?? 0;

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
                MenuCardImageWidget(item: item),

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
                        MenuCardVariantSelector(
                          item: item,
                          controller: controller,
                          selectedVariant: selectedVariant,
                          price: price,
                        ),

                      verticalSpace10,

                      MenuCardAddButton(
                        item: item,
                        controller: controller,
                        qty: qty,
                      ),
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
}
