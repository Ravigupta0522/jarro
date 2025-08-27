import 'dart:developer';

import 'package:readmore/readmore.dart';
import 'package:vfoods/core/common/widgets/item_counter_button.dart';
import 'package:vfoods/core/helpers/exports.dart';
import 'package:vfoods/core/models/response_model/menu/common_menu_res.dart';
import 'package:vfoods/core/models/response_model/menu/menu_cart_item.dart';
import 'package:vfoods/features/jarro/food_details/views/food_details_bottomsheet.dart';
import 'package:vfoods/features/jarro/jarro_home/controller/user_order_controller.dart';

class RowFoodCard extends GetView<UserOrderController> {
  final MenuItem menuItem;
  // final Function(int)? onQuantityChanged;

  const RowFoodCard({
    super.key,
    required this.menuItem,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: () {
        controller.menuDetails.value = menuItem;
        showModalBottomSheet(
          context: context,
          isScrollControlled: true,
          backgroundColor: Colors.transparent,
          builder: (_) => FoodDetailBottomSheet(menuItem),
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
                  Text(menuItem.name!.capitalize!, style: f16BoldBlack),
                  verticalSpace5,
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
                  Text(
                      "₹ ${menuItem.variants!.first.price!.toStringAsFixed(2)} (${menuItem.variants!.first.label} ${menuItem.variants!.first.quantityDesc})",
                      style: f14BoldBlack),
                  verticalSpace5,
                  Text("🕒 ${menuItem.preparationTime} min",
                      style: f12RegularGrey),
                  verticalSpace10,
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
                child: AddItemButtonWidget(
                  menuItem: menuItem,
                ),
              )
            ]),
          ],
        ),
      ),
    );
  }
}

class AddItemButtonWidget extends StatelessWidget {
  AddItemButtonWidget({super.key, required this.menuItem});
  final controller = Get.find<UserOrderController>();
  final MenuItem menuItem;

  @override
  Widget build(BuildContext context) {
    return Obx(() {
      if (!controller.isQuantitySelected(menuItem).value) {
        return SizedBox(
          width: 100,
          height: 40,
          child: PrimaryButton(
            backgroundColor: AppColors.green,
            onPressed: () {
              controller.onAddPressed(menuItem);
            },
            text: AppStrings.add,
          ),
        );
      }
      return ItemCounterButton(
        quantity: controller.menuCartList
            .firstWhere((item) => item.id == menuItem.id)
            .quantity,
        onIncrement: (quantity) {
          controller.onQuantityChanged(quantity, menuItem.id!);
        },
        onDecrement: (quantity) {
          controller.onQuantityChanged(quantity, menuItem.id!);
        },
      );
    });
  }
}
