import 'package:vfoods/core/helpers/exports.dart';
import 'package:vfoods/features/orders/order_controller.dart';
import 'package:vfoods/features/orders/views/widgets/order_card_widget.dart';
import 'package:vfoods/features/orders/views/widgets/order_pagging_widget.dart';
import 'package:vfoods/features/orders/views/widgets/order_search_bar_widget.dart';
import 'package:vfoods/features/orders/views/widgets/order_table_widget.dart';

class OrdersWidgets extends GetView<OrderController> {
  const OrdersWidgets({super.key});

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Padding(
        padding: const EdgeInsets.all(8.0),
        child: SingleChildScrollView(
          child: Column(
            children: [
              orderMenuCard(), //menu item
              const SizedBox(height: 20),
              const OrderSearchBarWidget(), //search bar
              const SizedBox(height: 20),
              const OrderTable(), // table
              const SizedBox(height: 16),
              const PaginationControls(), // paging
            ],
          ),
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
          title: "Pending ",
          count: "23",
          icon: Icons.access_time,
          color: Colors.purple.shade100,
        ),
        OrderCard(
          title: "Preparing",
          count: "15",
          icon: Icons.remove_circle_outline,
          color: Colors.yellow.shade100,
        ),
        OrderCard(
          title: "Completed",
          count: "42",
          icon: Icons.check_circle_outline,
          color: Colors.green.shade100,
        ),
        OrderCard(
          title: "Cancelled",
          count: "7",
          icon: Icons.cancel_outlined,
          color: Colors.red.shade100,
        ),
      ],
    );
  }
}
