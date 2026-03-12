import 'package:vfoods/core/helpers/exports.dart';
import 'dart:developer';
import 'package:vfoods/core/models/response_model/user_order/order_history_response.dart';
import 'package:vfoods/features/jarro_user/jarro_home/controller/order_history_controller.dart';
import 'package:vfoods/features/jarro_user/jarro_home/controller/user_order_controller.dart';
import 'package:vfoods/features/jarro_user/add_cart/widget/order_timer_card.dart';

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
            return Center(child: Text(AppStrings.noOrdersFound.tr));
          }

          return SingleChildScrollView(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            child: AnimatedShimmer(
              child: Column(
                children: [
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
                        // Show timer only for active orders
                        if (order.status == OrderStatus.pending ||
                            order.status == OrderStatus.preparing ||
                            order.status == OrderStatus.ready) ...[
                          OrderTimerCard(
                            orderTime: () {
                              final confirmedAt = order.timeStamp?.confirmedAt;
                              if (confirmedAt != null) {
                                if (confirmedAt is String) {
                                  return DateTime.tryParse(confirmedAt) ??
                                      order.createdAt ??
                                      DateTime.now();
                                } else if (confirmedAt is DateTime) {
                                  return confirmedAt;
                                }
                              }
                              return order.createdAt ?? DateTime.now();
                            }(),
                            totalDurationMinutes:
                                _calculateOrderDuration(order),
                            status: order.status ?? OrderStatus.pending,
                          ),
                          verticalSpace10,
                        ],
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
                  // Show charges summary (calculated from all non-cancelled orders)
                  if (controller.orderHistory.isNotEmpty)
                    _buildChargesSummary(controller.orderHistory),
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

    // Calculate order total from items only (not from charges.grandTotal)
    double orderTotal = 0.0;
    for (var item in items) {
      final itemPrice = item.priceAtOrderTime ?? 0.0;
      final itemQuantity = item.quantity ?? 0;
      orderTotal += (itemPrice * itemQuantity);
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
                  "#${order.orderNumber ?? AppStrings.na.tr}",
                  style: f16BoldBlack.copyWith(color: AppColors.primary),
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
          verticalSpace5,
          const Divider(),

          // Items list
          priceSummaryDetails(items),

          verticalSpace5,
          const Divider(),

          // Order total with improved styling
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                AppStrings.orderTotal.tr,
                style: f16BoldBlack.copyWith(
                  fontSize: 17,
                  fontWeight: FontWeight.w700,
                ),
              ),
              Text(
                "${AppStrings.rupeeSymbol.tr}${orderTotal.toStringAsFixed(1)}",
                style: f18BoldBlack.copyWith(
                  color: AppColors.green,
                  fontWeight: FontWeight.w700,
                  fontSize: 18,
                ),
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
        Text(AppStrings.orderedItems.tr, style: f15BoldBlack),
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
                      Text(
                        name,
                        style: f16BoldBlack.copyWith(
                          fontSize: 16,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      verticalSpace5,
                      Text(
                        "${AppStrings.quantity.tr}: $quantity / ${item.variantLabel?.capitalizeFirstLetter() ?? ""}",
                        style: f14RegularGrey.copyWith(
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                      verticalSpace5,
                      Row(
                        children: [
                          const Icon(Icons.access_time_rounded,
                              size: 14, color: AppColors.orange),
                          horizontalSpace5,
                          Text(
                            _getItemDuration(name),
                            style: const TextStyle(
                              fontSize: 12,
                              color: AppColors.orange,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
                Text(
                  "${AppStrings.rupeeSymbol.tr}$totalPrice ${AppStrings.per.tr}",
                  style: f16BoldBlack.copyWith(
                    fontSize: 16,
                    fontWeight: FontWeight.w700,
                    color: AppColors.black87,
                  ),
                )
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
            padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 16),
            decoration: BoxDecoration(
              color: AppColors.primary.withOpacity(0.06),
              borderRadius: BorderRadius.circular(12),
              border: Border.all(
                color: AppColors.primary.withOpacity(0.3),
                width: 1.5,
              ),
            ),
            child: Row(
              children: [
                const Icon(
                  Icons.add_circle,
                  color: AppColors.primary,
                  size: 24,
                ),
                horizontalSpace10,
                Expanded(
                  child: Text(
                    AppStrings.addMoreItems.tr,
                    style: f16BoldBlack.copyWith(
                      color: AppColors.primary,
                      fontWeight: FontWeight.w600,
                      fontSize: 16,
                    ),
                  ),
                ),
                Icon(
                  Icons.arrow_forward_ios,
                  size: 16,
                  color: AppColors.primary.withOpacity(0.7),
                ),
              ],
            ),
          ),
        ),
        verticalSpace5,
        Row(
          children: [
            const Icon(Icons.info_outline, size: 18, color: Colors.grey),
            horizontalSpace8,
            Expanded(
              child: Text(
                AppStrings.addMoreItemsInfo.tr,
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
      title: Text(AppStrings.preprationDetails.tr, style: f16BoldWhite),
    );
  }

  // Helper for rounded cards with improved styling
  Widget buildCard(
      {required Widget child, Color color = AppColors.white, Border? border}) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 15),
      decoration: BoxDecoration(
        color: color,
        borderRadius: BorderRadius.circular(16),
        border: border ??
            Border.all(color: AppColors.grey.withOpacity(0.1), width: 1),
        boxShadow: [
          BoxShadow(
            color: AppColors.black.withOpacity(0.08),
            blurRadius: 16,
            offset: const Offset(0, 4),
            spreadRadius: 0,
          ),
          BoxShadow(
            color: AppColors.black.withOpacity(0.04),
            blurRadius: 8,
            offset: const Offset(0, 2),
            spreadRadius: 0,
          ),
        ],
      ),
      child: child,
    );
  }

  Widget buildPriceRow(String title, String value, {bool bold = false}) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            title,
            style: bold
                ? f16BoldBlack.copyWith(
                    fontSize: 17, fontWeight: FontWeight.w700)
                : f15RegularBlack.copyWith(fontWeight: FontWeight.w500),
          ),
          Text(
            value,
            style: bold
                ? f16BoldBlack.copyWith(
                    fontSize: 18,
                    fontWeight: FontWeight.w300,
                    color: AppColors.green,
                  )
                : f15RegularBlack.copyWith(
                    fontWeight: FontWeight.w600,
                    color: AppColors.black87,
                  ),
          ),
        ],
      ),
    );
  }

  // Build charges summary calculating totals from all non-cancelled orders
  Widget _buildChargesSummary(List<OrderHistory> orders) {
    double totalSubTotal = 0;
    double totalGrandTotal = 0;
    Map<String, double> aggregatedCharges = {};

    bool hasActiveOrders = false;

    // Iterate through orders and sum up values for non-cancelled orders
    for (var order in orders) {
      if (order.status != OrderStatus.cancelled) {
        hasActiveOrders = true;
        final charges = order.charges;
        if (charges != null) {
          totalSubTotal += (charges.subTotal ?? 0);
          totalGrandTotal += (charges.grandTotal ?? 0);

          // Aggregate named charges (tax, service charge, etc)
          if (charges.appliedCharges != null) {
            for (var charge in charges.appliedCharges!) {
              final name = charge.name ?? AppStrings.charge.tr;
              final amount = charge.amount ?? 0;
              aggregatedCharges[name] = (aggregatedCharges[name] ?? 0) + amount;
            }
          }
        }
      }
    }

    if (!hasActiveOrders) {
      return const SizedBox.shrink();
    }

    return buildCard(
      child: Column(
        children: [
          // Sub total
          buildPriceRow(AppStrings.subTotal.tr,
              '${AppStrings.rupeeSymbol.tr}${totalSubTotal.toStringAsFixed(2)}'),

          // Applied charges
          ...aggregatedCharges.entries
              .where((entry) => entry.value > 0)
              .map((entry) {
            return buildPriceRow(
              entry.key,
              '${AppStrings.rupeeSymbol.tr}${entry.value.toStringAsFixed(2)}',
            );
          }),

          const Divider(),

          // Grand total
          buildPriceRow(
            AppStrings.keyGrandTotal.tr,
            '${AppStrings.rupeeSymbol.tr}${totalGrandTotal.toStringAsFixed(2)}',
            bold: true,
          ),
        ],
      ),
    );
  }

  int _calculateOrderDuration(OrderHistory order) {
    if (order.items == null || order.items!.isEmpty) return 35;

    int maxDuration = 0;
    // We can access the menu list from UserOrderController to find prep times
    // Note: This relies on the menu list being loaded.
    try {
      if (Get.isRegistered<UserOrderController>()) {
        final userOrderController = Get.find<UserOrderController>();

        for (var item in order.items!) {
          // Try to find the item by name since we don't have ID in OrderHistory items
          final menuItem = userOrderController.menuList
              .firstWhereOrNull((element) => element.name == item.name);

          if (menuItem != null && menuItem.preparationTime != null) {
            if (menuItem.preparationTime! > maxDuration) {
              maxDuration = menuItem.preparationTime!;
            }
          }
        }
      }
    } catch (e) {
      log("Error calculating order duration: $e");
    }

    return maxDuration > 0 ? maxDuration : 35; // Default to 35 if no info found
  }

  String _getItemDuration(String itemName) {
    if (itemName.isEmpty) return "15 ${AppStrings.minsLowerCase.tr}";

    try {
      if (Get.isRegistered<UserOrderController>()) {
        final userOrderController = Get.find<UserOrderController>();
        final menuItem = userOrderController.menuList
            .firstWhereOrNull((element) => element.name == itemName);

        if (menuItem != null && menuItem.preparationTime != null) {
          return "${menuItem.preparationTime} ${AppStrings.minsLowerCase.tr}";
        }
      }
    } catch (e) {
      // safe fallback
    }

    // Fallback: Generate a consistent pseudo-random duration based on name
    final hash = itemName.codeUnits.fold(0, (sum, char) => sum + char);
    // Duration between 15 and 30 mins
    final minutes = 15 + (hash % 4) * 5;
    return "$minutes ${AppStrings.minsLowerCase.tr}";
  }
}
