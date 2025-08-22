import 'package:vfoods/core/helpers/exports.dart';
import 'package:vfoods/features/jarro/add_cart/views/prepration_details.dart';
import 'package:vfoods/features/jarro/add_cart/views/my_cart.dart';
import 'package:vfoods/features/jarro/jarro_home/controller/order_history_controller.dart';
import 'package:vfoods/features/jarro/jarro_home/controller/user_order_controller.dart';

class CartBottomButton extends GetView<UserOrderController> {
  const CartBottomButton({
    super.key,
  });

  @override
  Widget build(BuildContext context) {
    return Obx(() {
      if (controller.menuCartList.isNotEmpty) {
        final totalItems = controller.menuCartList.fold<int>(
          0,
          (sum, item) => sum + (item.quantity),
        );

        return ItemInCartButton(totalItems: totalItems);
      }
      if (Get.find<OrderHistoryController>().orderHistory.isNotEmpty) {
        return const PreparingButton();
      }

      return const SizedBox.shrink();
    });
  }
}

class ItemInCartButton extends StatelessWidget {
  const ItemInCartButton({
    super.key,
    required this.totalItems,
  });

  final int totalItems;

  @override
  Widget build(BuildContext context) {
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
  }
}

class PreparingButton extends StatelessWidget {
  const PreparingButton({
    super.key,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () => Navigator.push(
        context,
        MaterialPageRoute(
          builder: (_) => UserOrderDetails(
            status: "Completed",
            subTotal: 500,
            serviceCharge: 50,
            tableCharge: 20,
            grandTotal: 570,
            specialInstructions: "Less spicy",
            items: [
              {
                'name': 'Paneer Butter Masala',
                'quantity': 2,
                'price': 150,
              },
              {
                'name': 'Garlic Naan',
                'quantity': 3,
                'price': 50,
                'image': '',
              },
            ],
          ),
        ),
      ),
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
                const Text(
                  " Preparing your order...",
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
  }
}
