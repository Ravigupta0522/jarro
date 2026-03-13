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
      final ordersCount = controller.orders.length;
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
          title: AppStrings.noOrdersFound.tr,
          subtitle: controller.searchQuery.value.isNotEmpty ||
                  controller.startDate.value.isNotEmpty ||
                  controller.selectedStatusFilter.value != AppStrings.all.tr
              ? AppStrings.tryAdjustingFilters.tr
              : AppStrings.ordersWillAppearHere.tr,
        ),
      );
    }

    final isMobile = Helpers.isMobile;

    return Container(
      width: double.infinity,
      decoration: BoxDecoration(
        color: AppColors.white,
        borderRadius: BorderRadius.circular(12),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.04),
            blurRadius: 12,
            offset: const Offset(0, 4),
          ),
        ],
        border: Border.all(color: Colors.grey.shade200),
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(12),
        child: Column(
          children: [
            SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: ConstrainedBox(
                constraints: BoxConstraints(minWidth: constraints.maxWidth),
                child: DataTable(
                  headingRowColor:
                      MaterialStateProperty.all(const Color(0xFFF9FAFB)),
                  headingRowHeight: 48,
                  dataRowHeight: 60,
                  headingTextStyle: const TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                    color: Color(0xFF6B7280),
                    letterSpacing: 0.5,
                  ),
                  dataRowColor:
                      MaterialStateProperty.resolveWith<Color?>((states) {
                    if (states.contains(MaterialState.hovered)) {
                      return AppColors.primary.withOpacity(0.04);
                    }
                    return AppColors.white;
                  }),
                  dividerThickness: 1,
                  horizontalMargin: 24,
                  columnSpacing: 24,
                  border: TableBorder(
                    bottom: BorderSide(color: Colors.grey.shade200),
                    horizontalInside: BorderSide(color: Colors.grey.shade100),
                  ),
                  columns: _buildColumns(isMobile),
                  rows: controller.orders
                      .map((order) => _buildRow(order, isMobile))
                      .toList(),
                ),
              ),
            ),
            // Footer with count
            Container(
              width: double.infinity,
              padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
              decoration: BoxDecoration(
                color: Colors.white,
                border: Border(top: BorderSide(color: Colors.grey.shade200)),
              ),
              alignment: Alignment.centerRight,
              child: RichText(
                text: TextSpan(
                  style: TextStyle(
                    fontSize: 12,
                    color: Colors.grey.shade600,
                    fontFamily: 'Outfit',
                  ),
                  children: [
                    const TextSpan(text: '- '),
                    TextSpan(
                      text: '$ordersCount',
                      style: const TextStyle(
                        fontWeight: FontWeight.w700,
                        color: Colors.black87,
                      ),
                    ),
                    TextSpan(text: ' ${ordersCount == 1 ? 'order' : 'orders'}'),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  /// Build table headers
  List<DataColumn> _buildColumns(bool isMobile) {
    if (isMobile) {
      return [
        DataColumn(label: Text(AppStrings.orderId.tr.toUpperCase())),
        DataColumn(label: Text(AppStrings.customer.tr.toUpperCase())),
        DataColumn(label: Text(AppStrings.table.tr.toUpperCase())),
        DataColumn(label: Text(AppStrings.status.tr.toUpperCase())),
        DataColumn(label: Text(AppStrings.items.tr.toUpperCase())),
        DataColumn(label: Text(AppStrings.total.tr.toUpperCase())),
        DataColumn(label: Text(AppStrings.time.tr.toUpperCase())),
        DataColumn(label: Text(AppStrings.actions.tr.toUpperCase())),
      ];
    }
    return [
      DataColumn(label: Text(AppStrings.orderId.tr.toUpperCase())),
      DataColumn(label: Text(AppStrings.customer.tr.toUpperCase())),
      DataColumn(label: Text(AppStrings.mobile.tr.toUpperCase())),
      DataColumn(label: Text(AppStrings.table.tr.toUpperCase())),
      DataColumn(label: Text(AppStrings.items.tr.toUpperCase())),
      DataColumn(label: Text(AppStrings.total.tr.toUpperCase())),
      DataColumn(label: Text(AppStrings.status.tr.toUpperCase())),
      DataColumn(label: Text(AppStrings.time.tr.toUpperCase())),
      DataColumn(label: Text(AppStrings.dueIn.tr)),
      DataColumn(label: Text(AppStrings.actions.tr.toUpperCase())),
    ];
  }

  /// Build single order row
  DataRow _buildRow(AdminOrder order, bool isMobile) {
    if (isMobile) {
      return DataRow(
        cells: [
          DataCell(Text(
            order.orderNumber ?? AppStrings.dash.tr,
            style: const TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.w500,
                color: Color(0xFF111827)),
          )),
          DataCell(Text(
            order.user?.name ?? AppStrings.dash.tr,
            style: const TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.w500,
                color: Color(0xFF374151)),
          )),
          DataCell(Text(
            order.tableId?.tableNumber ?? AppStrings.dash.tr,
            style: const TextStyle(fontWeight: FontWeight.w600),
          )),
          DataCell(Obx(() {
            final idx = controller.orders.indexWhere((o) => o.id == order.id);
            final status =
                idx != -1 ? controller.orders[idx].status : order.status;
            return _buildStatusChip(status);
          })),
          DataCell(Text(
            order.items?.length.toString() ?? "0",
            style: const TextStyle(fontSize: 14, color: Color(0xFF374151)),
          )),
          DataCell(Text(
            "${AppStrings.rupee.tr}${_getOrderTotal(order).toStringAsFixed(2)}",
            style: const TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.w600,
              color: Color(0xFF111827),
            ),
          )),
          DataCell(Text(
            Helpers.timeAgo(order.timeStamp?.orderedAt),
            style: const TextStyle(fontSize: 13, color: Color(0xFF6B7280)),
          )),
          DataCell(_buildActions(order)),
        ],
      );
    }
    return DataRow(
      cells: [
        DataCell(Text(
          order.orderNumber ?? AppStrings.dash.tr,
          style: const TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.w500,
              color: Color(0xFF111827)),
        )),
        DataCell(Text(
          order.user?.name ?? AppStrings.dash.tr,
          style: const TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.w500,
              color: Color(0xFF374151)),
        )),
        DataCell(ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 100),
          child: FittedBox(
            fit: BoxFit.scaleDown,
            alignment: Alignment.center,
            child: Text(
              order.user?.mobile ?? AppStrings.dash.tr,
              style: const TextStyle(fontSize: 14, color: Color(0xFF6B7280)),
            ),
          ),
        )),
        DataCell(Text(
          order.tableId?.tableNumber ?? AppStrings.dash.tr,
          style: const TextStyle(fontWeight: FontWeight.w600),
        )),
        DataCell(Text(
          order.items?.length.toString() ?? "0",
          style: const TextStyle(fontSize: 14, color: Color(0xFF374151)),
        )),
        DataCell(Text(
          "${AppStrings.rupee.tr}${_getOrderTotal(order).toStringAsFixed(2)}",
          style: const TextStyle(
            fontSize: 14,
            fontWeight: FontWeight.w600,
            color: Color(0xFF111827),
          ),
        )),
        DataCell(Obx(() {
          final idx = controller.orders.indexWhere((o) => o.id == order.id);
          final status =
              idx != -1 ? controller.orders[idx].status : order.status;
          return _buildStatusChip(status);
        })),
        DataCell(Text(
          Helpers.timeAgo(order.timeStamp?.orderedAt),
          style: const TextStyle(fontSize: 13, color: Color(0xFF6B7280)),
        )),
        DataCell(_buildDueTime(order)),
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
      return Text(AppStrings.dash.tr,
          style: const TextStyle(color: Colors.grey));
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
      return Container(
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
        decoration: BoxDecoration(
          color: AppColors.orange.withOpacity(0.1),
          borderRadius: BorderRadius.circular(6),
        ),
        child: Text(
          AppStrings.dueNow.tr,
          style: const TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.bold,
              color: AppColors.orange),
        ),
      );
    }

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: (isOverdue ? AppColors.red : AppColors.green).withOpacity(0.1),
        borderRadius: BorderRadius.circular(6),
      ),
      child: Text(
        isOverdue
            ? "${AppStrings.overdue.tr} ${minutes}m"
            : "${AppStrings.inText.tr} ${minutes}m",
        style: TextStyle(
          fontSize: 12,
          fontWeight: FontWeight.bold,
          color: isOverdue ? AppColors.red : AppColors.green,
        ),
      ),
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
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: status?.color.withOpacity(0.15),
        border: Border.all(
            color: status?.color.withOpacity(0.2) ?? Colors.transparent),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Text(
        status?.label ?? AppStrings.dash.tr,
        style: TextStyle(
          fontSize: 12,
          fontWeight: FontWeight.w600,
          color: status?.color,
        ),
      ),
    );
  }

  /// Build row action buttons (dropdown + view)
  Widget _buildActions(AdminOrder order) {
    final isCancelled =
        order.status?.toString().toLowerCase().contains('cancelled') ?? false;
    return Row(
      mainAxisSize: MainAxisSize.min,
      mainAxisAlignment: MainAxisAlignment.end,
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

          // If status is not editable (like completed or ready), show as text label
          if (!isStatusEditable) {
            return Container(
              height: 40,
              padding: const EdgeInsets.symmetric(horizontal: 8),
              margin: const EdgeInsets.only(right: 8),
              alignment: Alignment.centerLeft,
              child: Text(
                currentStatus?.label ?? AppStrings.dash.tr,
                style: TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                  color: currentStatus?.color,
                ),
              ),
            );
          }

          // Otherwise show dropdown for editable statuses
          return Container(
            height: 40,
            padding: const EdgeInsets.symmetric(horizontal: 8),
            margin: const EdgeInsets.only(right: 8),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(6),
              border: Border.all(color: AppColors.grey300),
            ),
            child: DropdownButtonHideUnderline(
              child: DropdownButton<OrderStatus>(
                value: currentStatus,
                style: const TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w500,
                    color: Colors.black87),
                icon: const Icon(Icons.keyboard_arrow_down, size: 16),
                isDense: true,
                items: controller.statusList
                    .map((e) => DropdownMenuItem(
                          value: e,
                          child: Text(e.label),
                        ))
                    .toList(),
                onChanged: (value) async {
                  if (value != null) {
                    if (value.toString().toLowerCase().contains('cancelled')) {
                      Get.dialog(
                        ConfirmationDialog(
                          title: AppStrings.cancelOrder.tr,
                          message: AppStrings.cancelOrderConfirmation.tr,
                          confirmText: AppStrings.yesCancel.tr,
                          cancelText: AppStrings.no.tr,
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
              ),
            ),
          );
        }),
        HoverWidget(
          builder: (isHovered) {
            return InkWell(
              onTap: () async {
                controller.selectedOrder.value = order;
                await controller.fetchOrderWithCombinedItems(order);
                await controller.checkInvoiceExists(order);
                Get.to(() => const AdminOrderDetailsWidget());
              },
              child: Container(
                height: 40,
                width: 40,
                decoration: BoxDecoration(
                  color: isHovered
                      ? AppColors.primary.withOpacity(0.1)
                      : Colors.white,
                  borderRadius: BorderRadius.circular(6),
                  border: Border.all(
                      color: isHovered ? AppColors.primary : AppColors.grey300),
                ),
                child: Icon(Icons.visibility_outlined,
                    size: 20,
                    color:
                        isHovered ? AppColors.primary : AppColors.greyShade600),
              ),
            );
          },
        ),
        horizontalSpace8,
        HoverWidget(
          builder: (isHovered) {
            return InkWell(
              onTap: isCancelled
                  ? null
                  : () => controller.handleInvoiceButtonClick(order),
              child: Container(
                height: 40,
                width: 40,
                decoration: BoxDecoration(
                  color: isHovered
                      ? AppColors.primary.withOpacity(0.1)
                      : Colors.white,
                  borderRadius: BorderRadius.circular(6),
                  border: Border.all(
                      color: isHovered ? AppColors.primary : AppColors.grey300),
                ),
                child: Icon(Icons.receipt_long_outlined,
                    size: 20,
                    color:
                        isHovered ? AppColors.primary : AppColors.greyShade600),
              ),
            );
          },
        ),
      ],
    );
  }

  /// Helper method to get order total
  double _getOrderTotal(AdminOrder order) {
    final backendTotal = order.charges?.grandTotal;
    if (backendTotal != null && backendTotal > 0) {
      return backendTotal;
    }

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
