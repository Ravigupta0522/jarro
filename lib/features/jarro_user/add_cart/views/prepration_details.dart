import 'dart:developer';
import 'package:vfoods/core/helpers/exports.dart';
import 'package:vfoods/core/models/response_model/user_order/order_history_response.dart';
import 'package:vfoods/features/jarro_user/jarro_home/controller/order_history_controller.dart';
import 'package:vfoods/features/jarro_user/jarro_home/controller/user_order_controller.dart';
import 'package:vfoods/features/jarro_user/add_cart/views/widget/order_timer_card.dart';
import 'package:vfoods/features/jarro_user/add_cart/views/prepration_widgets/prep_add_more_items.dart';
import 'package:vfoods/features/jarro_user/add_cart/views/prepration_widgets/prep_charges_summary.dart';
import 'package:vfoods/features/jarro_user/add_cart/views/prepration_widgets/prep_order_items.dart';
import 'package:vfoods/features/jarro_user/add_cart/views/prepration_widgets/prep_special_instructions.dart';

class PrepaarationDetails extends GetView<OrderHistoryController> {
  const PrepaarationDetails({super.key});

  @override
  Widget build(BuildContext context) {
    return PopScope(
      onPopInvokedWithResult: (didPop, result) {
        if (didPop && controller.orderHistory.isNotEmpty) {
          final userOrderController = Get.find<UserOrderController>();
          final latestOrder = controller.orderHistory.first;
          final correctParentOrderId =
              latestOrder.parentOrderId ?? latestOrder.id;
          userOrderController.parentOrderId.value = correctParentOrderId;
        }
      },
      child: Scaffold(
        backgroundColor: AppColors.white,
        appBar: AppBar(
          elevation: 0,
          backgroundColor: AppColors.green,
          foregroundColor: AppColors.white,
          title: const Text(AppStrings.preprationDetails, style: f16BoldWhite),
        ),
        body: Obx(() {
          if (controller.orderHistory.isEmpty) {
            return const Center(child: Text(AppStrings.noOrdersFound));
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
                        if (order.status == OrderStatus.pending ||
                            order.status == OrderStatus.preparing ||
                            order.status == OrderStatus.ready) ...[
                          OrderTimerCard(
                            orderTime: _resolveOrderTime(order),
                            totalDurationMinutes:
                                _calculateOrderDuration(order),
                            status: order.status ?? OrderStatus.pending,
                          ),
                          verticalSpace10,
                        ],
                        PrepOrderItemsGrouped(
                          order: order,
                          getItemDuration: _getItemDuration,
                        ),
                        verticalSpace10,
                        if (order.specialInstructions != null &&
                            order.specialInstructions!.trim().isNotEmpty)
                          PrepSpecialInstructions(
                            specialInstructions: order.specialInstructions!,
                          ),
                      ],
                    );
                  }),
                  PrepAddMoreItems(controller: controller),
                  verticalSpace10,
                  PrepChargesSummary(orders: controller.orderHistory),
                ],
              ),
            ),
          );
        }),
      ),
    );
  }

  DateTime _resolveOrderTime(OrderHistory order) {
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
  }

  int _calculateOrderDuration(OrderHistory order) {
    if (order.items == null || order.items!.isEmpty) return 35;
    int maxDuration = 0;
    try {
      if (Get.isRegistered<UserOrderController>()) {
        final userOrderController = Get.find<UserOrderController>();
        for (var item in order.items!) {
          final menuItem = userOrderController.menuList
              .firstWhereOrNull((e) => e.name == item.name);
          if (menuItem != null &&
              menuItem.preparationTime != null &&
              menuItem.preparationTime! > maxDuration) {
            maxDuration = menuItem.preparationTime!;
          }
        }
      }
    } catch (e) {
      log("Error calculating order duration: $e");
    }
    return maxDuration > 0 ? maxDuration : 35;
  }

  String _getItemDuration(String itemName) {
    if (itemName.isEmpty) return "15 ${AppStrings.minsLowerCase}";
    try {
      if (Get.isRegistered<UserOrderController>()) {
        final userOrderController = Get.find<UserOrderController>();
        final menuItem = userOrderController.menuList
            .firstWhereOrNull((e) => e.name == itemName);
        if (menuItem != null && menuItem.preparationTime != null) {
          return "${menuItem.preparationTime} ${AppStrings.minsLowerCase}";
        }
      }
    } catch (_) {}
    final hash = itemName.codeUnits.fold(0, (sum, c) => sum + c);
    final minutes = 15 + (hash % 4) * 5;
    return "$minutes ${AppStrings.minsLowerCase}";
  }
}
