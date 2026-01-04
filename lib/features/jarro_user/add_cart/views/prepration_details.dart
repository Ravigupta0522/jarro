import 'package:vfoods/core/helpers/exports.dart';
import 'package:vfoods/core/models/response_model/user_order/order_history_response.dart';
import 'package:vfoods/features/jarro_user/jarro_home/controller/order_history_controller.dart';
import 'package:vfoods/features/jarro_user/jarro_home/controller/user_order_controller.dart';

class PrepaarationDetails extends GetView<OrderHistoryController> {
  const PrepaarationDetails({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.white,
      appBar: appBar(),
      body: Obx(() {
        if (controller.orderHistory.isEmpty) {
          return const Center(child: Text('No orders found'));
        }

        // Calculate overall totals
        double totalSubtotal = 0;
        double totalServiceCharge = 0;
        double totalTableCharge = 0;
        double totalDiscount = 0;
        double totalGrandTotal = 0;
        Map<String, double> totalTaxes = {};

        for (var order in controller.orderHistory) {
          totalSubtotal += order.charges?.subTotal ?? 0;
          totalServiceCharge += (order.charges?.serviceCharge is int
              ? (order.charges?.serviceCharge as int).toDouble()
              : order.charges?.serviceCharge?.toDouble() ?? 0);
          totalTableCharge += (order.charges?.tableCharge is int
              ? (order.charges?.tableCharge as int).toDouble()
              : order.charges?.tableCharge?.toDouble() ?? 0);
          totalDiscount += (order.charges?.discount is int
              ? (order.charges?.discount as int).toDouble()
              : order.charges?.discount?.toDouble() ?? 0);
          totalGrandTotal += order.charges?.grandTotal ?? 0;

          if (order.charges?.taxes != null) {
            for (var tax in order.charges!.taxes!) {
              final taxName = tax.name ?? 'Tax';
              final taxAmount = (tax.amount is int
                      ? (tax.amount as int).toDouble()
                      : tax.amount?.toDouble()) ??
                  0;
              totalTaxes[taxName] = (totalTaxes[taxName] ?? 0) + taxAmount;
            }
          }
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

                // Loop through all orders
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

                // Add more items button (only show once)
                buildCard(
                  child: addMoreItems(),
                ),
                verticalSpace10,

                // Overall total summary
                buildCard(
                  child: Column(
                    children: [
                      buildPriceRow(AppStrings.subtotal,
                          "₹${totalSubtotal.toStringAsFixed(2)}"),
                      ...totalTaxes.entries.map((entry) => buildPriceRow(
                          entry.key, "₹${entry.value.toStringAsFixed(2)}")),
                      buildPriceRow(AppStrings.serviceCharge,
                          "₹${totalServiceCharge.toStringAsFixed(2)}"),
                      buildPriceRow(AppStrings.tableCharge,
                          "₹${totalTableCharge.toStringAsFixed(2)}"),
                      buildPriceRow(AppStrings.discount,
                          "₹${totalDiscount.toStringAsFixed(2)}"),
                      const Divider(),
                      buildPriceRow(
                        AppStrings.grandTotal,
                        "₹${totalGrandTotal.toStringAsFixed(2)}",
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
                "₹${charges?.grandTotal?.toStringAsFixed(1) ?? '0'}",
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
                        "Qty: $quantity / ${item.variantLabel?.camelCase ?? ""}",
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
            // ✅ Get UserOrderController and set parent order ID
            final userOrderController = Get.find<UserOrderController>();
            final latestOrder = controller.orderHistory.first;

            // ✅ Determine the correct parent order ID
            // If the latest order is already a child order, use its parentOrderId
            // Otherwise, use the latest order's own ID as the parent
            final correctParentOrderId =
                latestOrder.parentOrderId ?? latestOrder.id;

            // ✅ Debug: Log the order ID being set
            if (kDebugMode) {
              print("🔍 Latest Order ID: ${latestOrder.id}");
              print(
                  "🔍 Latest Order's Parent ID: ${latestOrder.parentOrderId}");
              print("🔍 Setting Parent Order ID: $correctParentOrderId");
              print("🔍 Order Number: ${latestOrder.orderNumber}");
            }

            userOrderController.parentOrderId.value = correctParentOrderId;

            Get.close(1);
            // Get.back();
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
        // === Info message ===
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
