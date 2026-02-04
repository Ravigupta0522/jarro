import 'package:vfoods/core/common/widgets/item_counter_button.dart';
import 'package:vfoods/core/helpers/exports.dart';
import 'package:vfoods/core/models/response_model/menu/common_menu_res.dart';
import 'package:vfoods/features/admin/manual_bill/controller/manual_bill_controller.dart';

class MenuCardAddButton extends StatelessWidget {
  final MenuItem item;
  final ManualBillController controller;
  final int qty;

  const MenuCardAddButton({
    super.key,
    required this.item,
    required this.controller,
    required this.qty,
  });

  @override
  Widget build(BuildContext context) {
    if (qty > 0) {
      return Center(
        child: SizedBox(
          height: 32,
          child: ItemCounterButton(
            quantity: qty,
            onIncrement: (_) => controller.addItem(item),
            onDecrement: (_) => controller.decreaseItem(item),
          ),
        ),
      );
    }
    return _buildAddButton(item);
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
