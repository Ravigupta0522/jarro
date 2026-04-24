import 'package:vfoods/core/helpers/exports.dart';
import 'package:vfoods/features/jarro_user/add_cart/my_cart.dart';
import 'package:vfoods/features/jarro_user/add_cart/views/prepration_details.dart';
import 'package:vfoods/features/jarro_user/jarro_home/controller/order_history_controller.dart';
import 'package:vfoods/features/jarro_user/jarro_home/controller/user_order_controller.dart';
import 'package:vfoods/features/jarro_user/user%20payment/user_payment.dart';
import 'package:vfoods/features/jarro_user/user%20payment/controller/payment_controller.dart';

class CartBottomButton extends StatelessWidget {
  const CartBottomButton({super.key});

  @override
  Widget build(BuildContext context) {
    final userOrderController = Get.find<UserOrderController>();
    final orderHistoryController = Get.find<OrderHistoryController>();

    return Obx(() {
      if (userOrderController.menuCartList.isNotEmpty) {
        // ---- Case 1: Items in Cart ----
        return _buildCartButton(userOrderController);
      } else if (orderHistoryController.getFirstActiveOrderStatus != null) {
        // ---- Case 2: Active Order Status ----
        return _buildOrderStatusButton(orderHistoryController);
      } else {
        // ---- Case 3: Nothing ----
        return const SizedBox.shrink();
      }
    });
  }

  /// ---------------- BUILDERS ----------------

  /// Cart Button
  Widget _buildCartButton(UserOrderController controller) {
    final totalItems = controller.menuCartList.fold<int>(
      0,
      (sum, item) => sum + item.quantity,
    );

    return _BottomButtonContainer(
      child: ItemAddedInCartButton(totalItems: totalItems),
    );
  }

  /// Order Status Button
  Widget _buildOrderStatusButton(OrderHistoryController controller) {
    return _BottomButtonContainer(
      child: OrderStatusBottomButton(controller: controller),
    );
  }
}

/// ================= CART BUTTON =================
class ItemAddedInCartButton extends StatelessWidget {
  const ItemAddedInCartButton({super.key, required this.totalItems});
  final int totalItems;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () => Get.to(() => const MyCartScreen()),
      child: _buttonContainer(
        AppColors.primary,
        [
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Text("$totalItems ${AppStrings.itemsAdded.tr}", style: f16BoldWhite),
              horizontalSpace5,
              _arrowIcon(),
            ],
          ),
          AutoSizeText(
            AppStrings.woohooItemAdded.tr,
            minFontSize: 8,
            style: f12RegularWhite,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
        ],
      ),
    );
  }
}

/// ================= ORDER STATUS BUTTON =================
class OrderStatusBottomButton extends StatelessWidget {
  const OrderStatusBottomButton({super.key, required this.controller});
  final OrderHistoryController controller;

  @override
  Widget build(BuildContext context) {
    return Obx(() {
      final orderStatus =
          controller.getFirstActiveOrderStatus ?? OrderStatus.pending;

      return GestureDetector(
        onTap: () => _handleTap(orderStatus),
        child: _buttonContainer(
          controller.getColor(orderStatus),
          [
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text(_getTitleText(orderStatus), style: f16BoldWhite),
                horizontalSpace5,
                _arrowIcon(),
              ],
            ),
            verticalSpace2,
            Text(
              _getMessageText(orderStatus),
              style: f12RegularWhite,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
          ],
        ),
      );
    });
  }

  /// Handle button tap based on order status
  void _handleTap(OrderStatus status) {
    if (status == OrderStatus.delivered) {
      // Only navigate to payment if no orders are pending/preparing/ready
      if (!controller.isAnyOrderPending) {
        _navigateToPayment();
      } else {
        // Still have active orders, show preparation details
        Get.to(() => const PrepaarationDetails());
      }
    } else {
      // Navigate to preparation details for other statuses
      Get.to(() => const PrepaarationDetails());
    }
  }

  /// Navigate to payment screen with order amount
  void _navigateToPayment() {
    final order = controller.orderHistory.firstOrNull;
    if (order == null) return;

    Get.to(
      () => const UserPaymentScreen(),
      binding: BindingsBuilder.put(() => UserPaymentController()),
    );
  }

  /// ---------- Helpers ----------
  String _getTitleText(OrderStatus status) {
    switch (status) {
      case OrderStatus.pending:
        return AppStrings.orderPending.tr;
      case OrderStatus.preparing:
        return AppStrings.orderPreparing.tr;
      case OrderStatus.ready:
        return AppStrings.orderReady.tr;
      case OrderStatus.delivered:
        // Show "Pay Now" only if no orders are pending
        if (controller.isAnyOrderPending) {
          final count = controller.deliveredOrdersCount;
          return count == 1
              ? AppStrings.orderDeliveredSingular.tr
              : "$count ${AppStrings.orderDeliveredPlural.tr}";
        }
        return AppStrings.payNow.tr;

      default:
        return "";
    }
  }

  String _getMessageText(OrderStatus status) {
    switch (status) {
      case OrderStatus.pending:
        return AppStrings.hangTightMessage.tr;
      case OrderStatus.preparing:
        return AppStrings.cookingProgressMessage.tr;
      case OrderStatus.ready:
        return AppStrings.allSetMessage.tr;
      case OrderStatus.delivered:
        if (controller.isAnyOrderPending) {
          final pending = controller.pendingOrdersCount;
          return "$pending ${AppStrings.pendingProcessMessage.tr}";
        }
        return AppStrings.paymentMessage.tr;
      case OrderStatus.cancelled:
        return AppStrings.orderCancelledMessage.tr;
      default:
        return "";
    }
  }
}

/// ================= COMMON CONTAINERS =================

/// Outer shadow container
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

/// Reusable button container style
Widget _buttonContainer(Color color, List<Widget> children) {
  return Container(
    height: 60,
    padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 5),
    decoration: BoxDecoration(
      color: color,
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
      children: children,
    ),
  );
}

/// Common arrow icon
Widget _arrowIcon() {
  return const CircleAvatar(
    radius: 8,
    backgroundColor: AppColors.white,
    child: Icon(Icons.arrow_forward, size: 13, color: AppColors.primary),
  );
}
