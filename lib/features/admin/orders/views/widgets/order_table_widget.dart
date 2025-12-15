// ignore_for_file: deprecated_member_use

import 'package:vfoods/core/models/response_model/admin_order/admin_order_response.dart';
import 'package:vfoods/features/admin/invoice/create_invoice.dart';
import 'package:vfoods/features/admin/orders/admin_order_controller.dart';
import 'package:vfoods/features/admin/orders/views/widgets/admin_order_details.dart';
import '../../../../../core/helpers/exports.dart';
import '../../../invoice/controller/create_invoice_controller.dart';

class OrderTable extends GetView<AdminOrderController> {
  const OrderTable({super.key});

  @override
  Widget build(BuildContext context) {
    return Obx(() {
      return AnimatedShimmer(
        isLoading: controller.isLoading.value,
        index: 0,
        child: LayoutBuilder(
          builder: (context, constraints) {
            return constraints.maxWidth < 900
                ? _buildMobileView()
                : _buildDesktopTable();
          },
        ),
      );
    });
  }

  // Mobile card view
  Widget _buildMobileView() {
    return ListView.separated(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      padding: const EdgeInsets.all(16),
      itemCount: controller.orders.length,
      separatorBuilder: (_, __) => const SizedBox(height: 12),
      itemBuilder: (_, index) => _buildOrderCard(controller.orders[index]),
    );
  }

  Widget _buildOrderCard(AdminOrder order) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.primary.withOpacity(0.2)),
        boxShadow: [
          BoxShadow(
            color: AppColors.primary.withOpacity(0.08),
            blurRadius: 12,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(order.orderNumber ?? "-", style: f16BoldBlack),
              Obx(() {
                final idx =
                    controller.orders.indexWhere((o) => o.id == order.id);
                final status =
                    idx != -1 ? controller.orders[idx].status : order.status;
                return _buildStatusChip(status);
              }),
            ],
          ),
          const SizedBox(height: 12),
          _buildInfoRow(Icons.person, order.user?.name ?? ""),
          _buildInfoRow(Icons.phone, order.user?.mobile ?? ""),
          _buildInfoRow(
              Icons.table_restaurant, order.tableId?.tableNumber ?? ""),
          _buildInfoRow(Icons.currency_rupee,
              "₹${order.charges?.grandTotal?.toStringAsFixed(2) ?? "0"}"),
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(
                child: OutlinedButton(
                  onPressed: () {
                    controller.selectedOrder.value = order;
                    Get.to(() => const AdminOrderDetailsWidget());
                  },
                  child: const Text('View'),
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: ElevatedButton(
                  onPressed: () {
                    Get.to(
                      () => CreateInvoiceScreen(),
                      binding:
                          BindingsBuilder.put(() => AdminInvoiceController()),
                      arguments: order,
                    );
                  },
                  child: const Text('Invoice'),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildInfoRow(IconData icon, String text) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Row(
        children: [
          Icon(icon, size: 16, color: AppColors.grey),
          const SizedBox(width: 8),
          Expanded(child: Text(text, style: f14RegularGrey)),
        ],
      ),
    );
  }

  // Desktop table view
  Widget _buildDesktopTable() {
    return Container(
      margin: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: AppColors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.primary.withOpacity(0.15)),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 16,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(16),
        child: SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          child: DataTable(
            headingRowColor: MaterialStateProperty.all(
              AppColors.primary.withOpacity(0.08),
            ),
            headingTextStyle: f14BoldBlack.copyWith(color: AppColors.primary),
            dataRowColor: MaterialStateProperty.resolveWith<Color?>((states) {
              if (states.contains(MaterialState.hovered)) {
                return AppColors.primary.withOpacity(0.04);
              }
              return null;
            }),
            columns: const [
              DataColumn(label: Text(AppStrings.orderId)),
              DataColumn(label: Text(AppStrings.customer)),
              DataColumn(label: Text(AppStrings.mobile)),
              DataColumn(label: Text(AppStrings.table)),
              DataColumn(label: Text(AppStrings.items)),
              DataColumn(label: Text(AppStrings.total)),
              DataColumn(label: Text(AppStrings.status)),
              DataColumn(label: Text(AppStrings.time)),
              DataColumn(label: Text(AppStrings.actions)),
            ],
            rows:
                controller.orders.map((order) => _buildDataRow(order)).toList(),
          ),
        ),
      ),
    );
  }

  DataRow _buildDataRow(AdminOrder order) {
    return DataRow(
      cells: [
        DataCell(Text(order.orderNumber ?? "-")),
        DataCell(Text(order.user?.name ?? "")),
        DataCell(Text(order.user?.mobile ?? "")),
        DataCell(Text(order.tableId?.tableNumber ?? "")),
        DataCell(Text(order.items?.length.toString() ?? "0")),
        DataCell(
            Text("₹${order.charges?.grandTotal?.toStringAsFixed(2) ?? "0"}")),
        DataCell(Obx(() {
          final idx = controller.orders.indexWhere((o) => o.id == order.id);
          final status =
              idx != -1 ? controller.orders[idx].status : order.status;
          return _buildStatusChip(status);
        })),
        DataCell(Text(Helpers.timeAgo(order.timeStamp?.orderedAt))),
        DataCell(Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            DropdownButton<OrderStatus>(
              value: order.status,
              underline: const SizedBox.shrink(),
              items: controller.statusList
                  .map((e) => DropdownMenuItem(value: e, child: Text(e.label)))
                  .toList(),
              onChanged: (value) async {
                if (value != null) {
                  await controller.updateOrderStatus(order.id ?? "", value);
                }
              },
            ),
            TextButton(
              onPressed: () {
                controller.selectedOrder.value = order;
                Get.to(() => const AdminOrderDetailsWidget());
              },
              child: const Text('View'),
            ),
            TextButton(
              onPressed: () {
                Get.to(
                  () => CreateInvoiceScreen(),
                  binding: BindingsBuilder.put(() => AdminInvoiceController()),
                  arguments: order,
                );
              },
              child: const Text('Invoice'),
            ),
          ],
        )),
      ],
    );
  }

  Widget _buildStatusChip(OrderStatus? status) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: status?.color ?? AppColors.grey,
        borderRadius: BorderRadius.circular(8),
      ),
      child: Text(
        status?.label ?? "-",
        style: f12RegularWhite.copyWith(fontWeight: FontWeight.w600),
      ),
    );
  }
}
