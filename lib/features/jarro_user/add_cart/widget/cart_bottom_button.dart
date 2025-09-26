import 'package:vfoods/core/helpers/exports.dart';
import 'package:vfoods/features/jarro_user/add_cart/views/prepration_details.dart';
import 'package:vfoods/features/jarro_user/add_cart/views/my_cart.dart';
import 'package:vfoods/features/jarro_user/jarro_home/controller/order_history_controller.dart';
import 'package:vfoods/features/jarro_user/jarro_home/controller/user_order_controller.dart';

class CartBottomButton extends StatelessWidget {
  const CartBottomButton({super.key});

  @override
  Widget build(BuildContext context) {
    final userOrderController = Get.find<UserOrderController>();
    final orderHistoryController = Get.find<OrderHistoryController>();

    return Obx(() {
      // 1️⃣ If cart has items, show cart button
      if (userOrderController.menuCartList.isNotEmpty) {
        final totalItems = userOrderController.menuCartList.fold<int>(
          0,
          (sum, item) => sum + item.quantity,
        );
        return ItemAddedInCartButton(totalItems: totalItems);
      }

      // 2️⃣ If there is an active order (pending/preparing/ready), show order status button
      final activeStatus = orderHistoryController.getFirstActiveOrderStatus;
      if (activeStatus != null) {
        return const OrderStatusBottomButton();
      }

      // 3️⃣ If delivered/cancelled or empty cart + no active order, hide button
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
                  style: f16BoldWhite,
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
                style: f16BoldWhite,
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
  const OrderStatusBottomButton({super.key});

  @override
  Widget build(BuildContext context) {
    final orderController = Get.find<OrderHistoryController>();

    return Obx(() {
      final orderStatus =
          orderController.getFirstActiveOrderStatus ?? OrderStatus.pending;

      final statusColor = _getStatusColor(orderStatus);
      final titleText = _getTitleText(orderStatus);
      final messageText = _getMessageText(orderStatus);

      return GestureDetector(
        onTap: () => Get.to(() => const UserOrderDetails()),
        child: Container(
          height: 60,
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 5),
          decoration: BoxDecoration(
            color: statusColor,
            boxShadow: const [
              BoxShadow(
                  color: Colors.black12, blurRadius: 6, offset: Offset(0, -2))
            ],
          ),
          child: Column(
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(titleText, style: f16BoldWhite),
                  horizontalSpace5,
                  const CircleAvatar(
                    radius: 8,
                    backgroundColor: AppColors.white,
                    child: Icon(Icons.arrow_forward,
                        size: 13, color: AppColors.primary),
                  )
                ],
              ),
              verticalSpace5,
              Text(messageText, style: f12RegularWhite),
            ],
          ),
        ),
      );
    });
  }

// ------------------- Helper Functions -------------------
  Color _getStatusColor(OrderStatus status) {
    switch (status) {
      case OrderStatus.pending:
        return Colors.orange;
      case OrderStatus.preparing:
        return Colors.blue;
      case OrderStatus.ready:
        return Colors.green;
      case OrderStatus.delivered:
      case OrderStatus.cancelled:
        return Colors.transparent; // won't show
      default:
        return Colors.grey;
    }
  }

  String _getTitleText(OrderStatus status) {
    switch (status) {
      case OrderStatus.pending:
        return "Order Pending";
      case OrderStatus.preparing:
        return "Order Preparing";
      case OrderStatus.ready:
        return "Order Ready";
      default:
        return "";
    }
  }

  String _getMessageText(OrderStatus status) {
    switch (status) {
      case OrderStatus.pending:
        return "Hang tight… your feast is about to begin 🍴";
      case OrderStatus.preparing:
        return "Cooking in progress… yummy vibes loading 😋";
      case OrderStatus.ready:
        return "All set! Your food is ready to serve 🔥";
      default:
        return "";
    }
  }
}
