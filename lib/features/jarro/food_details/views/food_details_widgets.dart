import 'package:vfoods/core/helpers/exports.dart';
import 'package:vfoods/features/jarro/jarro_home/controller/user_order_controller.dart';

class FoodDetailBottomSheet extends GetView<UserOrderController> {
  const FoodDetailBottomSheet({super.key});

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: const BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      child: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Close button
            Align(
              alignment: Alignment.topRight,
              child: IconButton(
                icon: const Icon(Icons.close),
                onPressed: () => Get.back(),
              ),
            ),

            // Food Image
            ClipRRect(
              child: Image.asset(
                Assets.icons.burger.path,
                width: double.infinity,
                height: 200,
                fit: BoxFit.cover,
              ),
            ),

            // Details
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
                      Text(
                          "${controller.menuDetails.value!.preparationTime} min"),
                    ],
                  ),
                  verticalSpace10,

                  Text(
                    controller.menuDetails.value!.name ?? '',
                    style: const TextStyle(
                        fontSize: 20, fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 6),

                  Text(
                    "₹${controller.menuDetails.value!.price}",
                    style: const TextStyle(
                        fontSize: 18, fontWeight: FontWeight.w600),
                  ),

                  verticalSpace10,

                  Text(
                    controller.menuDetails.value!.description ?? '',
                    style: const TextStyle(color: Colors.black54),
                  ),
                  const SizedBox(height: 20),

                  // ADD button
                  Row(
                    mainAxisAlignment: MainAxisAlignment.end,
                    children: [
                      ElevatedButton(
                        style: ElevatedButton.styleFrom(
                          backgroundColor: AppColors.primary,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(8),
                          ),
                        ),
                        onPressed: () {
                          Get.back();
                          // controller.incrementQuantity(
                          //     controller.menuDetails.value!.name!);
                        },
                        child: const Text(
                          AppStrings.add,
                          style: f12SemiboldWhite,
                        ),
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
