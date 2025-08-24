import 'package:vfoods/core/common/widgets/item_counter_button.dart';
import 'package:vfoods/core/helpers/exports.dart';
import 'package:vfoods/features/jarro/jarro_home/controller/user_order_controller.dart';

class FoodDetailBottomSheet extends GetView<UserOrderController> {
  const FoodDetailBottomSheet({super.key});

  @override
  Widget build(BuildContext context) {
    final menu = controller.menuDetails.value!;

    return Container(
      decoration: const BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      child: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            // Stack for Image + Close Icon
            Stack(
              children: [
                // Food Image
                ClipRRect(
                  borderRadius:
                      const BorderRadius.vertical(top: Radius.circular(20)),
                  child: menu.imageUrls == null || menu.imageUrls!.isEmpty
                      ? Image.asset(
                          Assets.icons.burger.path,
                          width: double.infinity,
                          height: 250,
                          fit: BoxFit.cover,
                        )
                      : Image.network(
                          menu.imageUrls!.first,
                          width: double.infinity,
                          height: 250,
                          fit: BoxFit.cover,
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
                    menu.name ?? '',
                    style: const TextStyle(
                        fontSize: 20, fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 6),

                  Text(
                    "₹${menu.price?.toStringAsFixed(2) ?? '0'}",
                    style: const TextStyle(
                        fontSize: 18, fontWeight: FontWeight.w600),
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
                      Obx(() {
                        if (!controller.menuCartList.contains(menu)) {
                          return SizedBox(
                            width: 120,
                            height: 45,
                            child: PrimaryButton(
                              backgroundColor: AppColors.green,
                              onPressed: () {
                                menu.quantity = 1;
                                controller.menuCartList.add(menu);
                                Get.back();
                              },
                              text: AppStrings.add,
                            ),
                          );
                        }
                        return ItemCounterButton(
                          quantity: menu.quantity,
                          onIncrement: (quantity) {
                            menu.quantity = quantity;
                          },
                          onDecrement: (quantity) {
                            if (quantity == 0) {
                              controller.menuCartList.remove(menu);
                            } else {
                              menu.quantity = quantity;
                            }
                          },
                        );
                      }),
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
