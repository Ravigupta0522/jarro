import 'package:vfoods/core/helpers/exports.dart';
import 'package:vfoods/core/models/response_model/menu/common_menu_res.dart';
import 'package:vfoods/features/jarro_user/jarro_home/controller/user_order_controller.dart';
import 'package:vfoods/features/jarro_user/user_widgets/add_item_button.dart';

import '../widgets/food_img_slider.dart';

class FoodDetailBottomSheet extends GetView<UserOrderController> {
  final MenuItem menuItem;
  const FoodDetailBottomSheet(this.menuItem, {super.key});

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.of(context).size;

    return Container(
      constraints: BoxConstraints(
        maxHeight: size.height * 0.6,
      ),
      decoration: const BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          foodImageArea(size),
          Expanded(
            child: SingleChildScrollView(
              physics: const BouncingScrollPhysics(),
              child: Padding(
                padding:
                    const EdgeInsets.symmetric(horizontal: 18, vertical: 12),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    headerRow(),
                    dividerLine(),
                    preparationTime(),
                    verticalSpace10,
                    menuVariants(),
                    verticalSpace10,
                    menuDescription(),
                    verticalSpace20,
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Divider dividerLine() => const Divider(thickness: 1, color: Colors.black12);

  /// --- Top Image with Close Button ---
  Widget foodImageArea(Size size) {
    return Stack(
      children: [
        ClipRRect(
          borderRadius: const BorderRadius.vertical(top: Radius.circular(28)),
          child: (menuItem.imageUrls == null || menuItem.imageUrls!.isEmpty)
              ? Image.asset(
                  Assets.icons.burger.path,
                  width: double.infinity,
                  height: size.height * 0.25,
                  fit: BoxFit.cover,
                )
              : FoodImageSlider(imageUrls: menuItem.imageUrls),
        ),
        Positioned(
          top: 14,
          right: 14,
          child: CircleAvatar(
            backgroundColor: Colors.black54,
            child: IconButton(
              icon: const Icon(Icons.close, color: Colors.white),
              onPressed: () => Get.back(),
            ),
          ),
        ),
      ],
    );
  }

  /// --- Header: Name + Add/Counter ---
  Widget headerRow() {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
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
          child: Text(menuItem.name ?? '', style: f22SemiboldBlack),
        ),
        AddItemButtonWidget(menuItem: menuItem),
      ],
    );
  }

  /// --- Variants ---
  Widget menuVariants() {
    if (menuItem.variants?.isEmpty ?? true) return const SizedBox();

    return Padding(
      padding: const EdgeInsets.only(top: 8, bottom: 6),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(AppStrings.variants.tr, style: f16BoldBlack),
          verticalSpace5,
          ...menuItem.variants!.map((variant) => Padding(
                padding: const EdgeInsets.symmetric(vertical: 2),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Expanded(
                        child: RichText(
                      text: TextSpan(
                        children: [
                          if (variant.label != null &&
                              variant.label!.isNotEmpty)
                            TextSpan(
                              text: variant.label!.capitalizeFirstLetter(),
                              style:
                                  f15BoldBlack.copyWith(color: Colors.black87),
                            ),
                          if (variant.label != null &&
                              variant.label!.isNotEmpty &&
                              variant.quantityDesc != null &&
                              variant.quantityDesc!.isNotEmpty) ...[
                            TextSpan(
                                text: " ${AppStrings.slash.tr} ",
                                style: f15RegularGrey),
                            TextSpan(
                              text:
                                  variant.quantityDesc!.capitalizeFirstLetter(),
                              style: f15BoldBlack.copyWith(color: Colors.grey),
                            ),
                          ],
                        ],
                      ),
                    )),
                    Text(
                      "${AppStrings.rupeeSymbol.tr}${variant.price?.toStringAsFixed(0) ?? '0'}",
                      style: f15BoldBlack,
                    ),
                  ],
                ),
              )),
        ],
      ),
    );
  }

  /// --- Description ---
  Widget menuDescription() {
    if ((menuItem.description ?? '').isEmpty) return const SizedBox();
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(AppStrings.description.tr, style: f16BoldBlack),
        Text(
          menuItem.description!,
          style: f15RegularGrey,
        ),
      ],
    );
  }

  /// --- Preparation Time ---
  Widget preparationTime() {
    if (menuItem.preparationTime == null) return const SizedBox();
    return Row(
      children: [
        const Icon(Icons.timer, size: 18, color: Colors.orange),
        horizontalSpace4,
        Text(
          "${AppStrings.preparedIn.tr} ${menuItem.preparationTime} ${AppStrings.min.tr}",
          style: f14BoldBlack.copyWith(color: Colors.orange),
        ),
      ],
    );
  }
}
