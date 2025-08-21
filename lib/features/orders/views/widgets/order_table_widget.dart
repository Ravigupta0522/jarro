import 'package:vfoods/core/helpers/extentions.dart';
import 'package:vfoods/core/models/response_model/admin_order/admin_order_response.dart';
import 'package:vfoods/features/orders/admin_order_controller.dart';

import '../../../../core/helpers/exports.dart';

class OrderTable extends GetView<AdminOrderController> {
  const OrderTable({super.key});

  @override
  Widget build(BuildContext context) {
    return Obx(() {
      if (controller.isLoading.value) {
        return const Center(child: CircularProgressIndicator());
      }
      if (controller.errorMessage.isNotEmpty) {
        return Center(child: Text(controller.errorMessage.value));
      }
      if (controller.orders.isEmpty) {
        return const Center(child: Text("No orders found"));
      }

      return LayoutBuilder(
        builder: (context, constraints) {
          return Container(
            margin: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: AppColors.white,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: AppColors.primary),
            ),
            child: SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: DataTable(
                columnSpacing: constraints.maxWidth > 600 ? 16 : 8,
                columns: const [
                  DataColumn(label: Text("ORDER ID")),
                  DataColumn(label: Text("CUSTOMER")),
                  DataColumn(label: Text("ITEMS")),
                  DataColumn(label: Text("TOTAL")),
                  DataColumn(label: Text("STATUS")),
                  DataColumn(label: Text("TIME")),
                  DataColumn(label: Text("ACTIONS")),
                ],
                rows: controller.orders.map((order) {
                  return buildRow(
                    order: order,
                  );
                }).toList(),
              ),
            ),
          );
        },
      );
    });
  }

  DataRow buildRow({required AdminOrder order}) {
    return DataRow(cells: [
      DataCell(Text(order.id ?? "-",
          style: const TextStyle(fontWeight: FontWeight.bold))),
      DataCell(Text("${order.user?.name ?? ""} (${order.user?.mobile ?? ""})")),
      DataCell(Text(order.items?.length.toString() ?? "0")),
      DataCell(Text("₹${order.charges?.grandTotal?.toStringAsFixed(2) ?? "0"}",
          style: const TextStyle(fontWeight: FontWeight.bold))),
      DataCell(Container(
        padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 5),
        decoration: BoxDecoration(
          color: order.status?.color ?? AppColors.grey,
          borderRadius: BorderRadius.circular(8),
        ),
        child: Text(
          order.status?.label ?? "-",
          style: f12RegularWhite,
        ),
      )),
      DataCell(Text(Helpers.timeAgo(order.timeStamp?.orderedAt!))),
      DataCell(Row(
        children: [
          DropdownButton<OrderStatus>(
            value: order.status,
            style: f12BoldBlack,
            items: controller.statusList
                .map((e) => DropdownMenuItem(value: e, child: Text(e.label)))
                .toList(),
            onChanged: (value) {
              if (value != null) {
                controller.updateOrderStatus(order.id ?? "", value);
              }
            },
          ),
          const SizedBox(width: 8),
          InkWell(
            onTap: () {
              // 🔍 TODO: Navigate to order detail screen
            },
            child: const Text("View", style: TextStyle(color: AppColors.blue)),
          ),
        ],
      )),
    ]);
  }
}

class OrderTableRow extends StatelessWidget {
  const OrderTableRow({super.key});

  @override
  Widget build(BuildContext context) {
    return const Placeholder();
  }
}
