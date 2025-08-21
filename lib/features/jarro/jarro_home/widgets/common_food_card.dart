import 'package:readmore/readmore.dart';
import 'package:vfoods/core/common/widgets/item_counter_button.dart';
import 'package:vfoods/core/helpers/exports.dart';
import 'package:vfoods/core/models/response_model/menu/common_menu_res.dart';
import 'package:vfoods/features/jarro/food_details/views/food_details_bottomsheet.dart';
import 'package:vfoods/features/jarro/jarro_home/controller/user_order_controller.dart';

class RowFoodCard extends GetView<UserOrderController> {
  final MenuItem menuItem;
  final Function(int)? onQuantityChanged;

  const RowFoodCard(
      {super.key, required this.menuItem, this.onQuantityChanged});

  @override
  Widget build(BuildContext context) {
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
        padding: const EdgeInsets.all(8),
        decoration: BoxDecoration(
          color: AppColors.white,
          borderRadius: BorderRadius.circular(10),
        ),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Text Column
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      const Text("🟩 ", style: f10RegularBlack),
                      horizontalSpace5,
                      Text("🕒 ${menuItem.preparationTime} min",
                          style: f12RegularGrey),
                    ],
                  ),
                  verticalSpace5,
                  Text(menuItem.name!, style: f16BoldBlack),
                  verticalSpace10,
                  Text("₹ ${menuItem.price!.toStringAsFixed(2)}",
                      style: f14BoldBlack),
                  verticalSpace10,
                  ReadMoreText(
                    menuItem.description ?? '',
                    trimMode: TrimMode.Line,
                    trimLines: 2,
                    colorClickableText: AppColors.primary,
                    trimCollapsedText: AppStrings.seemore,
                    // trimExpandedText: AppStrings.showLess,
                    moreStyle: const TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.bold,
                      color: AppColors.primary,
                    ),
                    lessStyle: const TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.bold,
                      color: AppColors.primary,
                    ),
                    style: const TextStyle(
                      fontSize: 13,
                      color: Colors.black54,
                    ),
                  ),
                ],
              ),
            ),

            Stack(clipBehavior: Clip.none, children: [
              Column(
                children: [
                  ClipRRect(
                    borderRadius: BorderRadius.circular(10),
                    child: menuItem.imageUrls!.isEmpty
                        ? Image.asset(
                            Assets.icons.pizza.path,
                            width: 130,
                            height: 130,
                            fit: BoxFit.cover,
                          )
                        : Image.network(
                            menuItem.imageUrls!.first,
                            width: 130,
                            height: 130,
                            fit: BoxFit.cover,
                          ),
                  ),
                ],
              ),
              Positioned(
                bottom: -15,
                right: 13,
                child: Obx(() {
                  if (!controller.menuCartList.contains(menuItem)) {
                    return SizedBox(
                      width: 100,
                      height: 40,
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
            ]),
          ],
        ),
      ),
    );
  }
}
