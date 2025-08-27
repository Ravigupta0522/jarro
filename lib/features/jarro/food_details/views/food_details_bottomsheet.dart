import 'package:vfoods/core/common/widgets/item_counter_button.dart';
import 'package:vfoods/core/helpers/exports.dart';
import 'package:vfoods/core/models/response_model/menu/common_menu_res.dart';
import 'package:vfoods/features/jarro/jarro_home/controller/user_order_controller.dart';
import 'package:vfoods/features/jarro/jarro_home/widgets/common_food_card.dart';

class FoodDetailBottomSheet extends GetView<UserOrderController> {
  final MenuItem menuItem;
  const FoodDetailBottomSheet(this.menuItem, {super.key});

  @override
  Widget build(BuildContext context) {
    final menu = menuItem;

    return Container(
      height: MediaQuery.of(context).size.height * 0.6,
      decoration: const BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      child: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Stack(
              children: [
                // Food Image
                SizedBox(
                  child: ClipRRect(
                    borderRadius:
                        const BorderRadius.vertical(top: Radius.circular(20)),
                    child: menu.imageUrls == null || menu.imageUrls!.isEmpty
                        ? Image.asset(
                            Assets.icons.burger.path,
                            width: double.infinity,
                            height: MediaQuery.of(context).size.height * 0.35,
                            fit: BoxFit.cover,
                          )
                        : Image.network(
                            menu.imageUrls!.first,
                            width: double.infinity,
                            height: MediaQuery.of(context).size.height * 0.35,
                            fit: BoxFit.cover,
                          ),
                  ),
                ),

                // Close Icon on top
                Positioned(
                  top: 16,
                  right: 16,
                  child: Container(
                    decoration: const BoxDecoration(
                      color: Colors.black26,
                      shape: BoxShape.circle,
                    ),
                    child: IconButton(
                      icon: const Icon(Icons.close, color: Colors.white),
                      onPressed: () => Get.back(),
                    ),
                  ),
                ),
              ],
            ),

            // Details Section
            Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    menu.name ?? '',
                    style: const TextStyle(
                        fontSize: 20, fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 6),

                  Text(
                      "₹ ${menuItem.variants!.first.price!.toStringAsFixed(2)} (${menuItem.variants!.first.label} ${menuItem.variants!.first.quantityDesc})",
                      style: f14BoldBlack),

                  verticalSpace5,
                  // Title + Time
                  Row(
                    children: [
                      const Icon(Icons.timer, size: 16, color: Colors.orange),
                      const SizedBox(width: 4),
                      Text("${menu.preparationTime} min"),
                    ],
                  ),
                  verticalSpace10,

                  Text(
                    menu.description ?? '',
                    style: const TextStyle(color: Colors.black54),
                  ),
                  const SizedBox(height: 20),

                  // ADD / Counter button
                  Row(
                    mainAxisAlignment: MainAxisAlignment.end,
                    children: [
                      AddItemButtonWidget(
                        menuItem: menu,
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
