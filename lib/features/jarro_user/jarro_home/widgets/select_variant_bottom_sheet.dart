import 'package:vfoods/core/helpers/exports.dart';
import 'package:vfoods/core/models/response_model/menu/common_menu_res.dart';
import 'package:vfoods/features/jarro_user/jarro_home/controller/user_order_controller.dart';

import '../../../../core/models/response_model/menu/menu_cart_item.dart';

class SelectItemVariantBottomSheetWidget extends StatelessWidget {
  final MenuItem menuItem;
  final CartMenuItem? cartItem; // For updating existing cart item
  final bool isCartUpdate; // Flag to indicate if updating cart item
  final controller = Get.find<UserOrderController>();

  SelectItemVariantBottomSheetWidget({
    super.key,
    required this.menuItem,
    this.cartItem,
    this.isCartUpdate = false,
  });

  @override
  Widget build(BuildContext context) {
    final screenHeight = MediaQuery.of(context).size.height;

    return SizedBox(
      height: screenHeight * 0.5,
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: const BoxDecoration(
          color: AppColors.white,
          borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            headerRow(),
            verticalSpace20,
            subTitleText(),
            verticalSpace15,
            Container(
              padding: const EdgeInsets.symmetric(
                horizontal: 12,
                vertical: 5,
              ),
              decoration: BoxDecoration(
                border: Border.all(color: Colors.grey.shade300),
                borderRadius: BorderRadius.circular(8),
              ),
              child: Column(
                children: menuItem.variants!.map((variant) {
                  return GestureDetector(
                    onTap: () => _onVariantSelected(variant),
                    child: Row(
                      children: [
                        Expanded(
                            child: RichText(
                          text: TextSpan(
                            children: [
                              if (variant.label != null &&
                                  variant.label!.isNotEmpty)
                                TextSpan(
                                  text: variant.label!.capitalizeFirstLetter(),
                                  style: f15BoldBlack.copyWith(
                                      color: Colors.black),
                                ),
                              if (variant.label != null &&
                                  variant.label!.isNotEmpty &&
                                  variant.quantityDesc != null &&
                                  variant.quantityDesc!.isNotEmpty) ...[
                                TextSpan(
                                  text: " ${AppStrings.slash.tr} ",
                                  style: const TextStyle(color: Colors.black),
                                ),
                                TextSpan(
                                  text: variant.quantityDesc!
                                      .capitalizeFirstLetter(),
                                  style:
                                      f15BoldBlack.copyWith(color: Colors.grey),
                                ),
                              ],
                            ],
                          ),
                        )),
                        Text(
                            "${AppStrings.rupeeSymbol.tr} ${variant.price!.toStringAsFixed(0)}",
                            style: f15BoldBlack),
                        Radio<MenuVariants>(
                          value: variant,
                          groupValue: isCartUpdate && cartItem != null
                              ? cartItem!.variant
                              : controller.selectedVariant[menuItem.id],
                          activeColor: AppColors.green,
                          onChanged: (value) {
                            if (value != null) {
                              _onVariantSelected(value);
                            }
                          },
                        ),
                      ],
                    ),
                  );
                }).toList(),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Column subTitleText() {
    return Column(
      children: [
        Align(
          alignment: Alignment.centerLeft,
          child: Text(
            isCartUpdate
                ? AppStrings.changeVariant.tr
                : AppStrings.keyQuantity.tr,
            style: f16BoldBlack,
          ),
        ),
        Align(
          alignment: Alignment.centerLeft,
          child: Text(
            isCartUpdate
                ? AppStrings.selectADifferentVariant.tr
                : AppStrings.selectAny1.tr,
            style: f13RegularGrey,
          ),
        ),
      ],
    );
  }

  Row headerRow() {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        ClipRRect(
          borderRadius: BorderRadius.circular(8),
          child: Image.network(
            menuItem.imageUrls?.isEmpty ?? true
                ? Assets.icons.pizza.path
                : menuItem.imageUrls!.first,
            width: 50,
            height: 50,
            fit: BoxFit.cover,
            errorBuilder: (_, __, ___) => Container(
              width: 50,
              height: 50,
              color: Colors.grey[300],
              child: const Icon(Icons.image_not_supported),
            ),
          ),
        ),
        horizontalSpace12,
        Expanded(
          child: Text(
            menuItem.name?.capitalizeFirstLetter() ?? '',
            style: f20BoldBlack,
            overflow: TextOverflow.ellipsis,
          ),
        ),
        GestureDetector(
          onTap: () => Get.back(),
          child: const Icon(Icons.close, size: 24),
        ),
      ],
    );
  }

  void _onVariantSelected(MenuVariants variant) {
    if (isCartUpdate && cartItem != null) {
      // Update existing cart item variant
      controller.updateCartItemVariant(cartItem!, variant);
    } else {
      // Add new item to cart
      controller.menuCartList.add(CartMenuItem(
        id: menuItem.id,
        name: menuItem.name,
        description: menuItem.description,
        imageUrls: menuItem.imageUrls,
        quantity: 1,
        price: variant.price!,
        variant: variant,
        preparationTime: menuItem.preparationTime ?? 0,
      ));

      controller.menuCartList.refresh();
      controller.updateUI.toggle();
    }

    // Close variant sheet
    Get.back();
  }
}
