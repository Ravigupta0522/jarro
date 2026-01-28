// ignore_for_file: deprecated_member_use
import 'package:vfoods/core/models/response_model/admin_order/admin_order_response.dart';
import 'package:vfoods/features/admin/orders/controller/admin_order_controller.dart';
import 'package:vfoods/features/admin/orders/views/order_details/admin_order_details.dart';
import 'package:vfoods/features/admin/menu/menu_controller.dart';
import 'package:vfoods/features/jarro_user/jarro_home/controller/user_order_controller.dart';

import '../../../../../core/helpers/exports.dart';

class OrderTable extends GetView<AdminOrderController> {
  const OrderTable({super.key});

  @override
  Widget build(BuildContext context) {
    return Obx(() {
      final ordersCount = controller.orders.length; // Make it reactive
      return AnimatedShimmer(
        isLoading: controller.isLoading.value,
        index: 0,
        child: LayoutBuilder(
          builder: (context, constraints) {
            return _buildTable(constraints, ordersCount);
          },
        ),
      );
    });
  }

  /// Build complete orders DataTable
  Widget _buildTable(BoxConstraints constraints, int ordersCount) {
    // Show empty state if no orders
    if (ordersCount == 0) {
      return ConstrainedBox(
        constraints: BoxConstraints(
          minHeight: Get.height * 0.9,
        ),
        child: EmptyStateWidget(
          imagePath: Assets.icons.emptyOrders.path,
          title: 'No Orders Found',
          subtitle: controller.searchQuery.value.isNotEmpty ||
                  controller.startDate.value.isNotEmpty ||
                  controller.selectedStatusFilter.value != "All Status"
              ? 'Try adjusting your filters'
              : 'Orders will appear here once placed',
        ),
      );
    }

    return Container(
      margin: const EdgeInsets.all(0),
      width: double.infinity,
      decoration: BoxDecoration(
        color: AppColors.white,
        borderRadius: BorderRadius.circular(0),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.04),
            blurRadius: 12,
            offset: const Offset(0, 4),
          ),
        ],
        border: Border.all(color: AppColors.primary.withOpacity(0.15)),
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(0),
        child: SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          child: ConstrainedBox(
            constraints: BoxConstraints(minWidth: constraints.maxWidth),
            child: DataTable(
              headingRowColor: MaterialStateProperty.all(
                  AppColors.primary.withOpacity(0.08)),
              headingTextStyle: f16BoldBlack.copyWith(color: AppColors.primary),
              dataRowColor: MaterialStateProperty.resolveWith<Color?>((states) {
                if (states.contains(MaterialState.hovered)) {
                  return AppColors.primary.withOpacity(0.04);
                }
                return null;
              }),
              dividerThickness: 0.7,
              columnSpacing: constraints.maxWidth > 600 ? 24 : 12,
              horizontalMargin: 16,
              columns: _buildColumns(),
              rows: controller.orders.map((order) => _buildRow(order)).toList(),
              dataTextStyle: f14RegularGrey,
            ),
          ),
        ),
      ),
    );
  }

  /// Build table headers
  List<DataColumn> _buildColumns() {
    return const [
      DataColumn(
          label: Padding(
              padding: EdgeInsets.symmetric(vertical: 8),
              child: Text(AppStrings.orderId, textAlign: TextAlign.center))),
      DataColumn(
          label: Padding(
              padding: EdgeInsets.symmetric(vertical: 8),
              child: Text(AppStrings.customer, textAlign: TextAlign.center))),
      DataColumn(
          label: Padding(
              padding: EdgeInsets.symmetric(vertical: 8),
              child: Text(AppStrings.mobile, textAlign: TextAlign.center))),
      DataColumn(
          label: Padding(
              padding: EdgeInsets.symmetric(vertical: 8),
              child: Text(AppStrings.table, textAlign: TextAlign.center))),
      DataColumn(
          label: Padding(
              padding: EdgeInsets.symmetric(vertical: 8),
              child: Text(AppStrings.items, textAlign: TextAlign.center))),
      DataColumn(
          label: Padding(
              padding: EdgeInsets.symmetric(vertical: 8),
              child: Text(AppStrings.total, textAlign: TextAlign.center))),
      DataColumn(
          label: Padding(
              padding: EdgeInsets.symmetric(vertical: 8),
              child: Text(AppStrings.status, textAlign: TextAlign.center))),
      DataColumn(
          label: Padding(
              padding: EdgeInsets.symmetric(vertical: 8),
              child: Text(AppStrings.time, textAlign: TextAlign.center))),
      DataColumn(
          label: Padding(
              padding: EdgeInsets.symmetric(vertical: 8),
              child: Text("Due In", textAlign: TextAlign.center))),
      DataColumn(
          label: Padding(
              padding: EdgeInsets.symmetric(vertical: 8),
              child: Text(AppStrings.actions, textAlign: TextAlign.center))),
    ];
  }

  /// Build single order row
  DataRow _buildRow(AdminOrder order) {
    return DataRow(
      cells: [
        DataCell(Padding(
          padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 4),
          child: Text(order.orderNumber ?? "-",
              style: f14RegularGrey, textAlign: TextAlign.center),
        )),
        DataCell(Padding(
          padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 4),
          child: Text(
            order.user?.name ?? "",
            style: f14BoldGrey,
            textAlign: TextAlign.center,
          ),
        )),
        DataCell(Padding(
          padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 4),
          child: Text(
            order.user?.mobile ?? "",
            style: f14RegularGrey,
            textAlign: TextAlign.center,
          ),
        )),
        DataCell(Padding(
          padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 4),
          child: Text(order.tableId?.tableNumber ?? "",
              style: f14BoldGrey, textAlign: TextAlign.center),
        )),
        DataCell(Padding(
          padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 4),
          child: Text(order.items?.length.toString() ?? "0",
              textAlign: TextAlign.center),
        )),
        DataCell(Padding(
          padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 4),
          child: Text(
            "₹${_getOrderTotal(order).toStringAsFixed(2)}",
            style: f14RegularGrey,
            textAlign: TextAlign.center,
          ),
        )),
        DataCell(Obx(() {
          final idx = controller.orders.indexWhere((o) => o.id == order.id);
          final status =
              idx != -1 ? controller.orders[idx].status : order.status;
          return _buildStatusChip(status);
        })),
        DataCell(Padding(
          padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 4),
          child: Text(Helpers.timeAgo(order.timeStamp?.orderedAt),
              textAlign: TextAlign.center),
        )),
        DataCell(Padding(
          padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 4),
          child: _buildDueTime(order),
        )),
        DataCell(_buildActions(order)),
      ],
    );
  }

  Widget _buildDueTime(AdminOrder order) {
    // Return empty for final states or pending
    if (order.status == OrderStatus.completed ||
        order.status == OrderStatus.delivered ||
        order.status == OrderStatus.cancelled ||
        order.status == OrderStatus.pending) {
      return const Text("-", textAlign: TextAlign.center);
    }

    // Try to get confirmation time, otherwise fall back to update time
    DateTime? startTime;
    final confirmedAt = order.timeStamp?.confirmedAt;

    if (confirmedAt != null) {
      if (confirmedAt is String) {
        startTime = DateTime.tryParse(confirmedAt);
      } else if (confirmedAt is DateTime) {
        startTime = confirmedAt;
      }
    }

    // Fallback if confirmedAt is issue
    startTime ??= order.updatedAt ?? order.createdAt ?? DateTime.now();

    // Dynamic duration based on items
    final durationMinutes = _calculateOrderDuration(order);

    final dueTime = startTime.add(Duration(minutes: durationMinutes));
    final now = DateTime.now();
    final difference = dueTime.difference(now);

    final isOverdue = difference.isNegative;
    final minutes = difference.inMinutes.abs();

    if (minutes == 0 && !isOverdue) {
      return Text(
        "Due now",
        style: f12BoldBlack.copyWith(color: AppColors.orange),
        textAlign: TextAlign.center,
      );
    }

    return Text(
      isOverdue ? "Overdue ${minutes}m" : "In ${minutes}m",
      style: f12BoldBlack.copyWith(
        color: isOverdue ? AppColors.red : AppColors.green,
      ),
      textAlign: TextAlign.center,
    );
  }

  int _calculateOrderDuration(AdminOrder order) {
    if (order.items == null || order.items!.isEmpty) return 35;

    int maxDuration = 0;
    try {
      // Check for Admin Menu Controller
      if (Get.isRegistered<AppMenuController>()) {
        final menuController = Get.find<AppMenuController>();
        for (var item in order.items!) {
          final menuItem = menuController.menuList
              .firstWhereOrNull((e) => e.name == item.name);
          if (menuItem != null && menuItem.preparationTime != null) {
            if (menuItem.preparationTime! > maxDuration) {
              maxDuration = menuItem.preparationTime!;
            }
          }
        }
      }
      // Fallback: Check for User Order Controller
      else if (Get.isRegistered<UserOrderController>()) {
        final userOrderController = Get.find<UserOrderController>();
        for (var item in order.items!) {
          final menuItem = userOrderController.menuList
              .firstWhereOrNull((e) => e.name == item.name);
          if (menuItem != null && menuItem.preparationTime != null) {
            if (menuItem.preparationTime! > maxDuration) {
              maxDuration = menuItem.preparationTime!;
            }
          }
        }
      }
    } catch (e) {
      // safely ignore
    }

    return maxDuration > 0 ? maxDuration : 35; // Default to 35
  }

  /// Build order status chip only
  Widget _buildStatusChip(OrderStatus? status) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
      decoration: BoxDecoration(
        color: status?.color ?? AppColors.grey,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Text(status?.label ?? "-", style: f12RegularWhite),
    );
  }

  /// Build row action buttons (dropdown + view)
  Widget _buildActions(AdminOrder order) {
    final isCancelled =
        order.status?.toString().toLowerCase().contains('cancelled') ?? false;
    return Row(
      children: [
        Obx(() {
          // Get the current status from the controller's orders list
          final idx = controller.orders.indexWhere((o) => o.id == order.id);
          final currentStatus =
              idx != -1 ? controller.orders[idx].status : order.status;

          // Check if current status is in the editable statusList
          final isCancelledStatus =
              currentStatus?.toString().toLowerCase().contains('cancelled') ??
                  false;
          final isStatusEditable =
              controller.statusList.contains(currentStatus) &&
                  !isCancelledStatus;

          // If status is not editable (like completed or ready), show as text only
          if (!isStatusEditable) {
            return Padding(
              padding: const EdgeInsets.symmetric(horizontal: 8),
              child: Text(
                currentStatus?.label ?? "-",
                style: f12BoldBlack,
              ),
            );
          }

          // Otherwise show dropdown for editable statuses
          return DropdownButton<OrderStatus>(
            value: currentStatus,
            style: f12BoldBlack,
            icon: const Icon(Icons.arrow_drop_down, size: 18),
            isDense: true,
            underline: const SizedBox.shrink(),
            alignment: Alignment.center,
            items: controller.statusList
                .map((e) => DropdownMenuItem(
                      value: e,
                      child: Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 4),
                        child: Text(e.label, style: f12BoldBlack),
                      ),
                    ))
                .toList(),
            onChanged: (value) async {
              if (value != null) {
                if (value.toString().toLowerCase().contains('cancelled')) {
                  Get.dialog(
                    ConfirmationDialog(
                      title: 'Cancel Order',
                      message: 'Are you sure you want to cancel this order?',
                      confirmText: 'Yes, Cancel',
                      cancelText: 'No',
                      confirmColor: Colors.red,
                      icon: Icons.cancel_outlined,
                      iconColor: Colors.red,
                      onConfirm: () async {
                        await controller.updateOrderStatus(
                            order.id ?? "", value);
                      },
                    ),
                  );
                } else {
                  await controller.updateOrderStatus(order.id ?? "", value);
                }
              }
            },
          );
        }),
        HoverWidget(
          builder: (isHovered) {
            return AnimatedContainer(
              duration: const Duration(milliseconds: 200),
              transform: isHovered
                  ? (Matrix4.identity()..scale(1.05))
                  : Matrix4.identity(),
              child: TextButton(
                onPressed: () async {
                  controller.selectedOrder.value = order;
                  // Fetch order with combined items from backend
                  await controller.fetchOrderWithCombinedItems(order);
                  // Check if invoice exists for this order
                  await controller.checkInvoiceExists(order);
                  Get.to(() => const AdminOrderDetailsWidget());
                },
                child: const Text('View'),
              ),
            );
          },
        ),
        horizontalSpace5,
        HoverWidget(
          builder: (isHovered) {
            return AnimatedContainer(
              duration: const Duration(milliseconds: 200),
              transform: isHovered
                  ? (Matrix4.identity()..translate(0.0, -2.0, 0.0))
                  : Matrix4.identity(),
              child: OutlinedButton.icon(
                style: OutlinedButton.styleFrom(
                  foregroundColor: AppColors.primary,
                  side: BorderSide(
                      color: isCancelled
                          ? AppColors.grey
                          : (isHovered
                              ? AppColors.primary
                              : AppColors.primary.withOpacity(0.7)),
                      width: isHovered ? 1.5 : 1.0),
                  backgroundColor:
                      isHovered ? AppColors.primary.withOpacity(0.05) : null,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(8),
                  ),
                  padding:
                      const EdgeInsets.symmetric(horizontal: 8, vertical: 6),
                  textStyle: f14BoldBlack,
                ),
                icon: const Icon(Icons.receipt_long, size: 18),
                label: const Text('Invoice'),
                onPressed: isCancelled
                    ? null
                    : () => controller.handleInvoiceButtonClick(order),
              ),
            );
          },
        ),
      ],
    );
  }

  /// Helper method to get order total
  /// Falls back to calculating from items if backend doesn't provide grandTotal
  double _getOrderTotal(AdminOrder order) {
    // First try to get from backend
    final backendTotal = order.charges?.grandTotal;
    if (backendTotal != null && backendTotal > 0) {
      return backendTotal;
    }

    // Fallback: Calculate from items (temporary workaround for backend issue)
    if (order.items != null && order.items!.isNotEmpty) {
      return order.items!.fold<double>(0, (sum, item) {
        final quantity = item.quantity ?? 0;
        final price = item.priceAtOrderTime ?? 0;
        return sum + (quantity * price);
      });
    }

    return 0;
  }
}
