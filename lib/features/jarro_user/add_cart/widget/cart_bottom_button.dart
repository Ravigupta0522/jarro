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
      Widget child;

      // 1️⃣ If cart has items, show cart button
      if (userOrderController.menuCartList.isNotEmpty) {
        final totalItems = userOrderController.menuCartList.fold<int>(
          0,
          (sum, item) => sum + item.quantity,
        );
        child = ItemAddedInCartButton(totalItems: totalItems);
      }
      // 2️⃣ If there is an active order, show order status button
      else if (orderHistoryController.getFirstActiveOrderStatus != null) {
        child = const OrderStatusBottomButton();
      }
      // 3️⃣ Else hide
      else {
        child = const SizedBox.shrink();
      }

      // 🛑 Agar kuch bhi nahi hai to return direct shrink
      if (child is SizedBox) return child;

      return Padding(
        padding: const EdgeInsets.only(bottom: 16, left: 16, right: 16),
        child: Container(
          decoration: BoxDecoration(
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(0.18),
                blurRadius: 18,
                spreadRadius: 2,
                offset: const Offset(0, 8),
              ),
            ],
          ),
          child: SizedBox(
            width: MediaQuery.of(context).size.width * 0.8,
            child: child,
          ),
        ),
      );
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
        height: 50,
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 5),
        decoration: BoxDecoration(
          color: AppColors.primary,
          borderRadius: BorderRadius.circular(50),
          boxShadow: const [
            BoxShadow(
              color: Colors.black26,
              blurRadius: 6,
              offset: Offset(0, 3),
            ),
          ],
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Flexible(
                  child: Text(
                    " $totalItems items added",
                    style: f16BoldWhite,
                    overflow: TextOverflow.ellipsis,
                    maxLines: 1,
                  ),
                ),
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
            verticalSpace3,
            const Flexible(
              child: AutoSizeText(
                "Woohoo! Item added, let’s get this feast started 🍽️",
                minFontSize: 8,
                style: f12RegularWhite,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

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
            borderRadius: BorderRadius.circular(50),
            boxShadow: const [
              BoxShadow(
                color: Colors.black26,
                blurRadius: 6,
                offset: Offset(0, 3),
              ),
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
