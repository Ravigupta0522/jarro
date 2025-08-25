import 'package:vfoods/core/models/response_model/admin_order/admin_order_response.dart';
import 'package:vfoods/features/orders/admin_order_controller.dart';
import 'package:vfoods/features/orders/views/widgets/admin_order_details.dart';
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
              child: buildDataTable(constraints.maxWidth),
            ),
          );
        },
      );
    });
  }

  ///  method for building the DataTable
  DataTable buildDataTable(double maxWidth) {
    return DataTable(
      columnSpacing: maxWidth > 600 ? 16 : 8,
      columns: buildColumns(),
      rows: controller.orders.map(buildRow).toList(),
    );
  }

  ///  method for building columns
  List<DataColumn> buildColumns() {
    return const [
      DataColumn(label: Text(AppStrings.orderId, style: f16BoldBlack)),
      DataColumn(label: Text(AppStrings.customer, style: f16BoldBlack)),
      DataColumn(label: Text(AppStrings.table, style: f16BoldBlack)),
      DataColumn(label: Text(AppStrings.items, style: f16BoldBlack)),
      DataColumn(label: Text(AppStrings.total, style: f16BoldBlack)),
      DataColumn(label: Text(AppStrings.status, style: f16BoldBlack)),
      DataColumn(label: Text(AppStrings.time, style: f16BoldBlack)),
      DataColumn(label: Text(AppStrings.actions, style: f16BoldBlack)),
    ];
  }

  ///  method for building a single row
  DataRow buildRow(AdminOrder order) {
    return DataRow(cells: [
      buildOrderIdCell(order),
      buildCustomerCell(order),
      buildTableCell(order),
      buildItemsCell(order),
      buildTotalCell(order),
      buildStatusCell(order),
      buildTimeCell(order),
      buildActionsCell(order),
    ]);
  }

  DataCell buildOrderIdCell(AdminOrder order) {
    return DataCell(Text(order.orderNumber ?? "-", style: f14RegularGrey));
  }

  DataCell buildCustomerCell(AdminOrder order) {
    return DataCell(Text(
      "${order.user?.name ?? ""} (${order.user?.mobile ?? ""})",
      style: f14BoldGrey,
    ));
  }

  DataCell buildTableCell(AdminOrder order) {
    return DataCell(Text(order.tableId?.tableNumber ?? "", style: f14BoldGrey));
  }

  DataCell buildItemsCell(AdminOrder order) {
    return DataCell(Text(order.items?.length.toString() ?? "0"));
  }

  DataCell buildTotalCell(AdminOrder order) {
    return DataCell(Text(
      "₹${order.charges?.grandTotal?.toStringAsFixed(2) ?? "0"}",
      style: f14RegularGrey,
    ));
  }

  DataCell buildStatusCell(AdminOrder order) {
    return DataCell(Container(
      padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 5),
      decoration: BoxDecoration(
        color: order.status?.color ?? AppColors.grey,
        borderRadius: BorderRadius.circular(8),
      ),
      child: Text(order.status?.label ?? "-", style: f12RegularWhite),
    ));
  }

  DataCell buildTimeCell(AdminOrder order) {
    return DataCell(Text(Helpers.timeAgo(order.timeStamp?.orderedAt!)));
  }

  DataCell buildActionsCell(AdminOrder order) {
    return DataCell(Row(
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
        TextButton(
          onPressed: () => Get.to(() => AdminOrderDetailsWidget(order: order)),
          child: const Text(AppStrings.view),
        ),
      ],
    ));
  }
}
