import 'package:vfoods/core/helpers/exports.dart';
import 'package:vfoods/features/jarro/add_cart/views/add_cart.dart';
import 'package:vfoods/features/jarro/jarro_home/controller/user_order_controller.dart';

class CartBottomBar extends GetView<UserOrderController> {
  const CartBottomBar({
    super.key,
  });

  @override
  Widget build(BuildContext context) {
    return Obx(() {
      if (controller.menuCartList.isEmpty) {
        return const SizedBox.shrink();
      }

      final totalItems = controller.menuCartList.fold<int>(
        0,
        (sum, item) => sum + (item.quantity ?? 0),
      );

      return GestureDetector(
        onTap: () => Get.to(const CartScreen()),
        child: Container(
          height: 60,
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 5),
          decoration: const BoxDecoration(
            color: AppColors.green,
            boxShadow: [
              BoxShadow(
                color: Colors.black12,
                blurRadius: 6,
                offset: Offset(0, -2),
              ),
            ],
          ),
          child: Column(
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(
                    " $totalItems items added",
                    style: f16BoldBoldWhite,
                  ),
                  // verticalSpace5,
                  horizontalSpace5,
                  const CircleAvatar(
                    radius: 8,
                    backgroundColor: AppColors.white,
                    child: Icon(
                      Icons.arrow_forward,
                      size: 13,
                      color: AppColors.primary,
                    ),
                  )
                ],
              ),
              verticalSpace5,
              const Text("Woohoo! Item added, let’s get this feast started 🍽️",
                  style: f12RegularWhite),
            ],
          ),
        ),
      );
    });
  }
}
