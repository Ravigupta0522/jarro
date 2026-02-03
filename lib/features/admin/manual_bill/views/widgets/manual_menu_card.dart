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
      final firstVariant =
          (item.variants?.isNotEmpty == true) ? item.variants!.first : null;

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
                                tooltip: AppStrings.selectVariant,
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
                                                  "${AppStrings.rupeeSymbol}${variant.price?.toInt() ?? 0}",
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
            "${AppStrings.rupeeSymbol}${price}",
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
              tooltip: AppStrings.selectVariant,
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
                                "${AppStrings.rupeeSymbol}${variant.price?.toInt() ?? 0}",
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
