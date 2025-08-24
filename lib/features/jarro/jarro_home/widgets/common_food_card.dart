import 'package:readmore/readmore.dart';
import 'package:vfoods/core/common/widgets/item_counter_button.dart';
import 'package:vfoods/core/helpers/exports.dart';
import 'package:vfoods/core/models/response_model/menu/common_menu_res.dart';
import 'package:vfoods/features/jarro/food_details/views/food_details_bottomsheet.dart';
import 'package:vfoods/features/jarro/jarro_home/controller/user_order_controller.dart';

class RowFoodCard extends GetView<UserOrderController> {
  final MenuItem menuItem;
  final Function(int)? onQuantityChanged;

  const RowFoodCard({
    super.key,
    required this.menuItem,
    this.onQuantityChanged,
  });

  @override
  Widget build(BuildContext context) {
    final String name = menuItem.name ?? "Unnamed Item";
    final String description =
        menuItem.description ?? "No description available";
    final double price = menuItem.price ?? 0;
    final int prepTime = menuItem.preparationTime ?? 0;
    final String? imageUrl =
        (menuItem.imageUrls != null && menuItem.imageUrls!.isNotEmpty)
            ? menuItem.imageUrls!.first
            : null;

    return InkWell(
      onTap: () {
        controller.menuDetails.value = menuItem;
        showModalBottomSheet(
          context: context,
          isScrollControlled: true,
          backgroundColor: Colors.transparent,
          builder: (_) => const FoodDetailBottomSheet(),
        );
      },
      child: Container(
        margin: const EdgeInsets.symmetric(vertical: 10),
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: AppColors.white,
          borderRadius: BorderRadius.circular(14),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.05),
              blurRadius: 6,
              offset: const Offset(0, 3),
            ),
          ],
        ),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // 📝 Left Side (Text)
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      const Text("🟩 ", style: f10RegularBlack),
                      horizontalSpace5,
                      Text("🕒 $prepTime min", style: f12RegularGrey),
                    ],
                  ),
                  verticalSpace5,
                  Text(name, style: f16BoldBlack),
                  verticalSpace5,
                  Text("₹ ${price.toStringAsFixed(2)}",
                      style: const TextStyle(
                          fontSize: 15,
                          fontWeight: FontWeight.bold,
                          color: Colors.green)),
                  ReadMoreText(
                    description,
                    trimMode: TrimMode.Line,
                    trimLines: 2,
                    colorClickableText: AppColors.primary,
                    trimCollapsedText: AppStrings.seemore,
                    moreStyle: const TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.bold,
                        color: AppColors.primary),
                    lessStyle: const TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.bold,
                        color: AppColors.primary),
                    style: const TextStyle(
                      fontSize: 13,
                      color: Colors.black54,
                    ),
                  ),
                ],
              ),
            ),

            // 🍕 Right Side (Image + Button)
            Stack(
              clipBehavior: Clip.none,
              children: [
                Column(
                  children: [
                    ClipRRect(
                      borderRadius: BorderRadius.circular(12),
                      child: imageUrl != null
                          ? Image.network(
                              imageUrl,
                              width: 120,
                              height: 120,
                              fit: BoxFit.cover,
                            )
                          : Container(
                              width: 120,
                              height: 120,
                              color: Colors.grey.shade200,
                              child: const Icon(Icons.fastfood,
                                  size: 40, color: Colors.orange),
                            ),
                    ),
                  ],
                ),

                // ➕ Add Button / Counter
                Positioned(
                  bottom: -15,
                  right: 12,
                  child: Obx(() {
                    if (!controller.menuCartList.contains(menuItem)) {
                      return SizedBox(
                        width: 90,
                        height: 36,
                        child: PrimaryButton(
                          backgroundColor: AppColors.green,
                          onPressed: () {
                            menuItem.quantity = 1;
                            controller.menuCartList.add(menuItem);
                          },
                          text: AppStrings.add,
                        ),
                      );
                    }
                    return ItemCounterButton(
                      quantity: menuItem.quantity,
                      onIncrement: (quantity) {
                        onQuantityChanged?.call(quantity);
                      },
                      onDecrement: (quantity) {
                        onQuantityChanged?.call(quantity);
                      },
                    );
                  }),
                )
              ],
            ),
          ],
        ),
      ),
    );
  }
}
