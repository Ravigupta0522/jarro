import 'package:vfoods/core/helpers/exports.dart';
import 'package:vfoods/features/orders/admin_order_controller.dart';
import 'package:vfoods/features/orders/views/widgets/order_card_widget.dart';
import 'package:vfoods/features/orders/views/widgets/order_search_bar_widget.dart';
import 'package:vfoods/features/orders/views/widgets/order_table_widget.dart';

class AdminOrdersWidgets extends GetView<AdminOrderController> {
  const AdminOrdersWidgets({super.key});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(8.0),
      child: SingleChildScrollView(
        child: Column(
          children: [
            orderMenuCard(),
            verticalSpace20,
            const OrderSearchBarWidget(), //search bar
            verticalSpace20,
            const OrderTable(), // table
            verticalSpace16,
            // const PaginationControls(), // pagination
            PrimaryButton(
                onPressed: () {
                  controller.fetchOrders();
                },
                text: "Load More")
          ],
        ),
      ),
    );
  }

  Wrap orderMenuCard() {
    return Wrap(
      spacing: 20,
      runSpacing: 20,
      alignment: WrapAlignment.start,
      children: [
        OrderCard(
          title: OrderStatus.pending.label,
          count: "23",
          icon: Icons.access_time,
          color: Colors.purple.shade100,
        ),
        OrderCard(
          title: OrderStatus.preparing.label,
          count: "15",
          icon: Icons.remove_circle_outline,
          color: Colors.yellow.shade100,
        ),
        OrderCard(
          title: OrderStatus.completed.label,
          count: "42",
          icon: Icons.check_circle_outline,
          color: Colors.green.shade100,
        ),
        OrderCard(
          title: OrderStatus.cancelled.label,
          count: "7",
          icon: Icons.cancel_outlined,
          color: Colors.red.shade100,
        ),
      ],
    );
  }
}
