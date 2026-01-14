import 'package:vfoods/core/helpers/exports.dart';
import 'package:vfoods/core/models/response_model/user_order/order_history_response.dart';
import 'package:vfoods/features/jarro_user/jarro_home/controller/order_history_controller.dart';
import 'package:vfoods/features/jarro_user/jarro_home/controller/user_order_controller.dart';

class PrepaarationDetails extends GetView<OrderHistoryController> {
  const PrepaarationDetails({super.key});

  @override
  Widget build(BuildContext context) {
    return PopScope(
      onPopInvokedWithResult: (didPop, result) {
        if (didPop && controller.orderHistory.isNotEmpty) {
          // Set parent order ID when user goes back
          final userOrderController = Get.find<UserOrderController>();
          final latestOrder = controller.orderHistory.first;
          final correctParentOrderId =
              latestOrder.parentOrderId ?? latestOrder.id;
          userOrderController.parentOrderId.value = correctParentOrderId;
        }
      },
      child: Scaffold(
        backgroundColor: AppColors.white,
        appBar: appBar(),
        body: Obx(() {
          if (controller.orderHistory.isEmpty) {
            return const Center(child: Text('No orders found'));
          }

          return SingleChildScrollView(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            child: AnimatedShimmer(
              child: Column(
                children: [
                  orderStatus(),
                  Lottie.asset(
                    Assets.lottie.coking.path,
                    width: 200,
                    height: 150,
                    repeat: true,
                  ),
                  verticalSpace10,
                  ...controller.orderHistory.map((order) {
                    return Column(
                      children: [
                        orderItemsGrouped(order),
                        verticalSpace10,
                        if (order.specialInstructions != null &&
                            order.specialInstructions!.trim().isNotEmpty)
                          summary(order.specialInstructions!),
                      ],
                    );
                  }),
                  buildCard(
                    child: addMoreItems(),
                  ),
                  verticalSpace10,
                  buildCard(
                    child: Column(
                      children: [
                        buildPriceRow(AppStrings.subtotal,
                            "₹${controller.totalSubtotal.toStringAsFixed(2)}"),
                        ...controller.totalCharges.entries.map((entry) =>
                            buildPriceRow(entry.key,
                                "₹${entry.value.toStringAsFixed(2)}")),
                        buildPriceRow(AppStrings.discount,
                            "₹${controller.totalDiscount.toStringAsFixed(2)}"),
                        const Divider(),
                        buildPriceRow(
                          AppStrings.grandTotal,
                          "₹${controller.totalGrandTotal.toStringAsFixed(2)}",
                          bold: true,
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          );
        }),
      ),
    );
  }

  Widget summary(String? specialInstructions) {
    if (specialInstructions == null || specialInstructions.trim().isEmpty) {
      return const SizedBox.shrink();
    }

    return Column(
      children: [
        buildCard(
          color: Colors.yellow.shade50,
          border: Border.all(color: Colors.yellow.shade200),
          child: Row(
            children: [
              const Icon(Icons.notes, color: AppColors.orange),
              horizontalSpace15,
              Expanded(
                child: Text(specialInstructions, style: f15RegularBlack),
              ),
            ],
          ),
        ),
        verticalSpace20,
      ],
    );
  }

  Widget orderItemsGrouped(OrderHistory order) {
    final items = order.items ?? [];
    final charges = order.charges;

    // Calculate order total with fallback
    double orderTotal = charges?.grandTotal ?? 0.0;

    // Fallback: If grandTotal is 0 or null, calculate from items
    if (orderTotal == 0.0 && items.isNotEmpty) {
      for (var item in items) {
        final itemPrice = item.priceAtOrderTime ?? 0.0;
        final itemQuantity = item.quantity ?? 0;
        orderTotal += (itemPrice * itemQuantity);
      }
    }

    return buildCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Order header with order number
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Expanded(
                child: Text(
                  "#${order.orderNumber ?? 'N/A'}",
                  style: f18BoldBlack.copyWith(color: AppColors.primary),
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                decoration: BoxDecoration(
                  color: AppColors.green.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Text(
                  order.status?.label ?? '',
                  style: f14BoldBlack.copyWith(color: AppColors.green),
                ),
              ),
            ],
          ),
          verticalSpace12,
          const Divider(),
          verticalSpace12,

          // Items list
          priceSummaryDetails(items),

          verticalSpace12,
          const Divider(),

          // Order total
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text("Order Total", style: f16BoldBlack),
              Text(
                "₹${orderTotal.toStringAsFixed(1)}",
                style: f16BoldBlack.copyWith(color: AppColors.green),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget orderItems(List<Item> items) {
    return buildCard(
      child: priceSummaryDetails(items),
    );
  }

  Column priceSummaryDetails(List<Item> items) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(AppStrings.orderedItems, style: f18BoldBlack),
        verticalSpace12,
        ListView.separated(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          itemCount: items.length,
          separatorBuilder: (_, __) => Divider(color: Colors.grey.shade300),
          itemBuilder: (_, index) {
            final item = items[index];
            final name = item.name ?? '';
            final quantity = item.quantity ?? 0;
            final price = item.priceAtOrderTime ?? 0;
            final totalPrice = price * quantity;

            return Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                ClipRRect(
                  borderRadius: BorderRadius.circular(8),
                  child: Container(
                    width: 60,
                    height: 60,
                    color: AppColors.grey200,
                    child: const Icon(Icons.fastfood,
                        size: 30, color: AppColors.primary),
                  ),
                ),
                horizontalSpace15,
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(name, style: f16BoldBlack),
                      verticalSpace5,
                      Text(
                        "Qty: $quantity / ${item.variantLabel?.capitalizeFirstLetter() ?? ""}",
                        style: f14BoldGrey,
                      ),
                    ],
                  ),
                ),
                Text("₹$totalPrice /-", style: f16BoldBlack)
              ],
            );
          },
        ),
      ],
    );
  }

  Column addMoreItems() {
    return Column(
      children: [
        GestureDetector(
          onTap: () {
            final userOrderController = Get.find<UserOrderController>();
            final latestOrder = controller.orderHistory.first;
            final correctParentOrderId =
                latestOrder.parentOrderId ?? latestOrder.id;

            userOrderController.parentOrderId.value = correctParentOrderId;
            Get.close(1);
          },
          child: Container(
            padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 12),
            decoration: BoxDecoration(
              color: AppColors.primary.withOpacity(0.04),
              borderRadius: BorderRadius.circular(8),
              border: Border.all(color: AppColors.grey300, width: 1),
            ),
            child: Row(
              children: [
                const Icon(Icons.add_circle,
                    color: AppColors.primary, size: 22),
                horizontalSpace10,
                Expanded(
                  child: Text(
                    AppStrings.addMoreItems,
                    style: f16BoldBlack.copyWith(
                      color: AppColors.primary.withOpacity(0.70),
                    ),
                  ),
                ),
                const Icon(Icons.arrow_forward_ios,
                    size: 16, color: AppColors.primary),
              ],
            ),
          ),
        ),
        verticalSpace5,
        Row(
          children: [
            const Icon(Icons.info_outline, size: 18, color: Colors.grey),
            horizontalSpace8,
            const Expanded(
              child: Text(
                AppStrings.addMoreItemsInfo,
                style: f14RegularGrey,
              ),
            ),
          ],
        ),
      ],
    );
  }

  AppBar appBar() {
    return AppBar(
      elevation: 0,
      backgroundColor: AppColors.green,
      foregroundColor: AppColors.white,
      title: const Text(AppStrings.preprationDetails, style: f16BoldWhite),
    );
  }

  Obx orderStatus() {
    return Obx(() {
      final latestOrder = controller.orderHistory.isNotEmpty
          ? controller.orderHistory.first
          : null;

      if (latestOrder == null) {
        return const SizedBox.shrink();
      }

      return Container(
        width: double.infinity,
        padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 18),
        decoration: BoxDecoration(
          gradient: LinearGradient(
            colors: [AppColors.green, Colors.green.shade400],
          ),
          borderRadius: BorderRadius.circular(14),
        ),
        child: Row(
          children: [
            const Icon(Icons.receipt_long, color: AppColors.white, size: 28),
            horizontalSpace15,
            Expanded(
              child: Text(
                "${AppStrings.yourOrderIsCurrently} ${latestOrder.status?.label}",
                style: f15BoldBlack.copyWith(color: AppColors.white),
              ),
            )
          ],
        ),
      );
    });
  }

  // Helper for rounded cards
  Widget buildCard(
      {required Widget child, Color color = AppColors.white, Border? border}) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 16),
      decoration: BoxDecoration(
        color: color,
        borderRadius: BorderRadius.circular(10),
        border: border,
        boxShadow: [
          BoxShadow(
            color: AppColors.black.withOpacity(0.05),
            blurRadius: 8,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      child: child,
    );
  }

  Widget buildPriceRow(String title, String value, {bool bold = false}) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(title, style: f16BoldBlack),
          Text(value, style: f16BoldBlack54),
        ],
      ),
    );
  }
}
