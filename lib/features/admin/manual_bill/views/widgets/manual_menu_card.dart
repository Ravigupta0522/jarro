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
                        Helpers.isDesktop
                            ? PopupMenuButton<MenuVariants>(
                                constraints:
                                    const BoxConstraints(minWidth: 220),
                                padding: EdgeInsets.zero,
                                elevation: 3,
                                shadowColor: Colors.black12,
                                color: Colors.white,
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(12),
                                  side: BorderSide(
                                      color: AppColors.grey.withOpacity(0.5)),
                                ),
                                tooltip: "Select Variant",
                                initialValue: selectedVariant,
                                offset: const Offset(0, 4),
                                onSelected: (variant) {
                                  controller.addOrIncrementVariant(
                                      item, variant);
                                },
                                itemBuilder: (context) {
                                  return item.variants!.map((variant) {
                                    final isSelected =
                                        selectedVariant?.label == variant.label;
                                    return PopupMenuItem<MenuVariants>(
                                      value: variant,
                                      height: 48,
                                      padding: EdgeInsets.zero,
                                      child: Container(
                                        padding: const EdgeInsets.symmetric(
                                            vertical: 10, horizontal: 16),
                                        decoration: BoxDecoration(
                                          color: isSelected
                                              ? AppColors.primary
                                              : Colors.transparent,
                                          border: item.variants!.last == variant
                                              ? null
                                              : Border(
                                                  bottom: BorderSide(
                                                      color: AppColors.grey
                                                          .withOpacity(0.1))),
                                        ),
                                        child: Row(
                                          mainAxisAlignment:
                                              MainAxisAlignment.spaceBetween,
                                          children: [
                                            Expanded(
                                              child: Column(
                                                crossAxisAlignment:
                                                    CrossAxisAlignment.start,
                                                mainAxisAlignment:
                                                    MainAxisAlignment.center,
                                                children: [
                                                  Text(
                                                    variant.label
                                                            ?.capitalizeFirstLetter() ??
                                                        "",
                                                    style: isSelected
                                                        ? f14BoldWhite
                                                        : f14RegularBlack,
                                                  ),
                                                  if (variant.quantityDesc !=
                                                      null)
                                                    Text(
                                                      variant.quantityDesc!,
                                                      style: isSelected
                                                          ? f12RegularWhite
                                                          : f12RegularGrey
                                                              .copyWith(
                                                                  fontSize: 11),
                                                    ),
                                                ],
                                              ),
                                            ),
                                            Row(
                                              children: [
                                                Text(
                                                  "₹${variant.price?.toInt() ?? 0}",
                                                  style: isSelected
                                                      ? f14BoldWhite
                                                      : f14BoldBlack,
                                                ),
                                                if (isSelected) ...[
                                                  horizontalSpace12,
                                                  const Icon(
                                                    Icons.check_circle_rounded,
                                                    color: Colors.white,
                                                    size: 18,
                                                  ),
                                                ]
                                              ],
                                            ),
                                          ],
                                        ),
                                      ),
                                    );
                                  }).toList();
                                },
                                child: _buildVariantChip(
                                    price, selectedVariant, item),
                              )
                            : GestureDetector(
                                onTap: () => controller.showVariantSelection(
                                    item, selectedVariant),
                                child: _buildVariantChip(
                                    price, selectedVariant, item),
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

  Widget _buildVariantChip(
      int price, MenuVariants? selectedVariant, MenuItem item) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: AppColors.primary.withOpacity(0.08),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: AppColors.primary.withOpacity(0.2)),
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
              selectedVariant?.label!.capitalizeFirstLetter() ?? "",
              style: f10RegularGrey,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
          ),
          horizontalSpace4,
          if (item.variants!.length > 1)
            Icon(
              Helpers.isDesktop
                  ? Icons.keyboard_arrow_down_rounded
                  : Icons.arrow_drop_down,
              size: 16,
              color: AppColors.primary,
            ),
        ],
      ),
    );
  }

  Widget _buildAddButton(MenuItem item) {
    if (item.variants != null && item.variants!.length > 1) {
      return Helpers.isDesktop
          ? PopupMenuButton<MenuVariants>(
              constraints: const BoxConstraints(minWidth: 220),
              tooltip: "Select Variant",
              offset: const Offset(0, 45),
              elevation: 3,
              shadowColor: Colors.black12,
              color: Colors.white,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
                side: BorderSide(color: AppColors.grey.withOpacity(0.5)),
              ),
              onSelected: (variant) {
                controller.addOrIncrementVariant(item, variant);
              },
              itemBuilder: (context) {
                return item.variants!.map((variant) {
                  final isLast = item.variants!.last == variant;
                  // Since we are adding a NEW item, technically none are "selected",
                  // unless we check referencing the item's first variant or similar default.
                  // However, often the user just wants to see the list.
                  // But if consistent UI is needed, we could check if this variant is present in cart?
                  // For now, let's keep it clean without a pre-checked mark unless requested,
                  // or just add the checkmark structure but defaulting to false isSelected
                  // if no "current selection" context exists (which is true for an "Add" button).
                  // WAIT - The user request implies they want the "desktop side ke dropdown" (plural/general) to have this.
                  // Let's check if the item is already in cart to show text selection, or just leave it blank.
                  // The previous code didn't calculate isSelected for Add Button.
                  // Let's maintain visual consistency: structure should match, but maybe checkmark only appears if we can determine selection.
                  // Actually, for an "Add" button, usually nothing is selected yet.
                  // However, if the user picks "Half" and adds it, next time they open it, it's still just an "Add" button.
                  // I will add the structure so it looks identical (wide width, light border), but the checkmark
                  // logic might be redundant if nothing is "selected".
                  // BUT, the prompt says "esme bhi right mark bnao" (make right mark in this too).
                  // "Esme bhi" likely refers to the dropdown I just edited (the label chip one).
                  // I will apply the style (width/border) to THIS button too for consistency,
                  // and include the checkmark logic structure, but logic-wise `isSelected` might be false always or based on something.
                  // Let's check if cart has it?
                  final cartItem = controller.cart.firstWhereOrNull((c) =>
                      c.id == item.id && c.variant?.label == variant.label);
                  final isSelected = cartItem != null;

                  return PopupMenuItem<MenuVariants>(
                    value: variant,
                    height: 48,
                    padding: EdgeInsets.zero,
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                          vertical: 10, horizontal: 16),
                      decoration: BoxDecoration(
                        color:
                            isSelected ? AppColors.primary : Colors.transparent,
                        border: isLast
                            ? null
                            : Border(
                                bottom: BorderSide(
                                    color: AppColors.grey.withOpacity(0.1))),
                      ),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Text(
                                  variant.label?.capitalizeFirstLetter() ?? "",
                                  style: isSelected
                                      ? f14BoldWhite
                                      : f14RegularBlack,
                                ),
                                if (variant.quantityDesc != null)
                                  Text(
                                    variant.quantityDesc!,
                                    style: isSelected
                                        ? f12RegularWhite
                                        : f12RegularGrey.copyWith(fontSize: 11),
                                  ),
                              ],
                            ),
                          ),
                          Row(
                            children: [
                              Text(
                                "₹${variant.price?.toInt() ?? 0}",
                                style:
                                    isSelected ? f14BoldWhite : f14BoldPrimary,
                              ),
                              if (isSelected) ...[
                                horizontalSpace12,
                                const Icon(
                                  Icons.check_circle_rounded,
                                  color: Colors.white,
                                  size: 18,
                                ),
                              ]
                            ],
                          ),
                        ],
                      ),
                    ),
                  );
                }).toList();
              },
              child: _buildAddButtonContainer(),
            )
          : GestureDetector(
              onTap: () => controller.showVariantSelection(item, null),
              child: _buildAddButtonContainer(),
            );
    }

    return GestureDetector(
      onTap: () => controller.onAddButtonPressed(item),
      child: _buildAddButtonContainer(),
    );
  }

  Widget _buildAddButtonContainer() {
    return HoverWidget(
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
          child: Center(
            child: Text(
              AppStrings.add,
              style: const TextStyle(
                color: AppColors.white,
                fontWeight: FontWeight.bold,
                fontSize: 14,
              ),
            ),
          ),
        );
      },
    );
  }
}
