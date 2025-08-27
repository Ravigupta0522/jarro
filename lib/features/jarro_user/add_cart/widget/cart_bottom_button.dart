import 'dart:developer';

import 'package:vfoods/core/helpers/exports.dart';
import 'package:vfoods/features/jarro_user/add_cart/views/prepration_details.dart';
import 'package:vfoods/features/jarro_user/add_cart/views/my_cart.dart';
import 'package:vfoods/features/jarro_user/jarro_home/controller/order_history_controller.dart';
import 'package:vfoods/features/jarro_user/jarro_home/controller/user_order_controller.dart';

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

        return ItemAddedInCartButton(totalItems: totalItems);
      }
      if (Get.find<OrderHistoryController>().orderHistory.isNotEmpty) {
        log(Get.find<OrderHistoryController>().orderHistory.length.toString());
        return const OrderStatusBottomButton();
      }

      return const SizedBox.shrink();
    });
  }
}

// Button shown when items are added to the cart
class ItemAddedInCartButton extends StatelessWidget {
  const ItemAddedInCartButton({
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

// Button shown when the order is pending
class OrderPendingButton extends StatelessWidget {
  const OrderPendingButton({
    super.key,
    required this.totalItems,
  });

  final int totalItems;

  @override
  Widget build(BuildContext context) {
    return Container(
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
    );
  }
}

// Button shown when the order is being prepared
class OrderStatusBottomButton extends StatelessWidget {
  const OrderStatusBottomButton({
    super.key,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () => Navigator.push(
        context,
        MaterialPageRoute(
          builder: (_) => const UserOrderDetails(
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
        decoration: BoxDecoration(
          color: statusColor, // Background color based on order status
          boxShadow: const [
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
                titleWidget, // Title widget displaying order status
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

            messageWidget, // Message widget displaying order status
          ],
        ),
      ),
    );
  }

  Widget get messageWidget {
    return Obx(() {
      switch (Get.find<OrderHistoryController>().getFirstActiveOrderStatus) {
        case OrderStatus.pending:
          return const Text(
            "Hang tight… your feast is about to begin 🍴",
            style: f12RegularWhite,
          );
        case OrderStatus.preparing:
          return const Text(
            "Cooking in progress… yummy vibes loading 😋",
            style: f12RegularWhite,
          );
        case OrderStatus.ready:
          return const Text(
            "All set! Your food is ready to serve 🔥",
            style: f12RegularWhite,
          );
        case OrderStatus.delivered:
          return const Text(
            "Bon appétit! Order delivered 🍕",
            style: f12RegularWhite,
          );
        default:
          return const Text(
            "Waiting for updates on your order ⏳",
            style: f12RegularWhite,
          );
      }
    });
  }

  Widget get titleWidget {
    return Obx(() {
      switch (Get.find<OrderHistoryController>().getFirstActiveOrderStatus) {
        case OrderStatus.pending:
          return const Text("Order Pending", style: f16BoldBoldWhite);
        case OrderStatus.preparing:
          return const Text("Order Preparing", style: f16BoldBoldWhite);
        case OrderStatus.ready:
          return const Text("Order Ready", style: f16BoldBoldWhite);
        case OrderStatus.delivered:
          return const Text("Order Delivered", style: f16BoldBoldWhite);
        default:
          return const Text("Unknown Status", style: f16BoldBoldWhite);
      }
    });
  }

  Color get statusColor {
    switch (Get.find<OrderHistoryController>().getFirstActiveOrderStatus) {
      case OrderStatus.pending:
        return Colors.orange; // pending = orange
      case OrderStatus.preparing:
        return Colors.blue; // preparing = blue
      case OrderStatus.ready:
        return Colors.green; // ready = green
      case OrderStatus.delivered:
        return Colors.purple; // delivered = purple
      case OrderStatus.cancelled:
        return Colors.red; // cancelled = red
      case OrderStatus.completed:
        return Colors.teal; // completed = teal
      default:
        return Colors.grey; // unknown = grey
    }
  }
}
