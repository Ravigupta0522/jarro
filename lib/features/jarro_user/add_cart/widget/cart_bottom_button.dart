import 'package:vfoods/core/helpers/exports.dart';
import 'package:vfoods/features/jarro_user/add_cart/views/my_cart.dart';
import 'package:vfoods/features/jarro_user/add_cart/views/prepration_details.dart';
import 'package:vfoods/features/jarro_user/jarro_home/controller/order_history_controller.dart';
import 'package:vfoods/features/jarro_user/jarro_home/controller/user_order_controller.dart';

class CartBottomButton extends StatelessWidget {
  const CartBottomButton({super.key});

  @override
  Widget build(BuildContext context) {
    final userOrderController = Get.find<UserOrderController>();
    final orderHistoryController = Get.find<OrderHistoryController>();

    return Obx(() {
      // Show cart button if items exist, else show order status, else nothing
      if (userOrderController.menuCartList.isNotEmpty) {
        final totalItems = userOrderController.menuCartList.fold<int>(
          0,
          (sum, item) => sum + item.quantity,
        );
        return _BottomButtonContainer(
          child: ItemAddedInCartButton(totalItems: totalItems),
        );
      } else if (orderHistoryController.getFirstActiveOrderStatus != null) {
        return const _BottomButtonContainer(
          child: OrderStatusBottomButton(),
        );
      } else {
        return const SizedBox.shrink();
      }
    });
  }
}

class ItemAddedInCartButton extends StatelessWidget {
  const ItemAddedInCartButton({super.key, required this.totalItems});
  final int totalItems;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () => Get.to(const CartScreen()),
      child: Container(
        height: 60,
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
                Text(
                  " $totalItems items added",
                  style: f16BoldWhite,
                  overflow: TextOverflow.ellipsis,
                  maxLines: 1,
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
            const AutoSizeText(
              "Woohoo! Item added, let’s get this feast started 🍽️",
              minFontSize: 8,
              style: f12RegularWhite,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
          ],
        ),
      ),
    );
  }
}

// Common container for bottom button with shadow and padding
class _BottomButtonContainer extends StatelessWidget {
  final Widget child;
  const _BottomButtonContainer({required this.child});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 10, left: 16, right: 16),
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

      final statusColor = orderController.getColor(orderStatus);
      final titleText = _getTitleText(orderStatus);
      final messageText = _getMessageText(orderStatus);

      return GestureDetector(
        onTap: () => Get.to(() => const PrepaarationDetails()),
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
  // Color now comes from orderController.getColor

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
