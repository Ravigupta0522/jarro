import 'package:vfoods/core/helpers/exports.dart';
import 'package:vfoods/core/models/response_model/admin_order/order_count_response.dart';
import 'package:vfoods/features/admin/orders/admin_order_controller.dart';
import 'package:vfoods/features/admin/orders/views/widgets/order_card_widget.dart';
import 'package:vfoods/features/admin/orders/views/widgets/order_search_bar_widget.dart';
import 'package:vfoods/features/admin/orders/views/widgets/order_table_widget.dart';

class AdminOrdersScreen extends GetView<AdminOrderController> {
  const AdminOrdersScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(8.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Obx(() {
                final counts = controller.orderCounts.value;

                if (counts == null) {
                  return const Center(child: CircularProgressIndicator());
                }

                return orderMenuCard(counts);
              }),
              verticalSpace20,
              searchBar(),
              verticalSpace20,
              table(),
            ],
          ),
        ),
      ),
      bottomNavigationBar: buildPagination(),
    );
  }

  OrderSearchBarWidget searchBar() => const OrderSearchBarWidget();

  Expanded table() {
    return Expanded(
      child: SingleChildScrollView(
        child: Column(
          children: [
            const OrderTable(),
            verticalSpace20,
          ],
        ),
      ),
    );
  }

  Widget buildPagination() {
    return Obx(() {
      return CommonPaginationWidget(
        totalPage: controller.totalPage(),
        currentPage: controller.currentPage(),
        totalItem: controller.totalItem(),
        limit: controller.limit(),
        onPageChanged: (page) {
          controller.currentPage(page);
          controller.fetchOrders();
        },
      );
    });
  }

  Widget orderMenuCard(Counts counts) {
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      child: Row(
        children: [
          OrderCard(
            title: OrderStatus.pending.label,
            count: counts.pending.toString(),
            icon: Icons.access_time,
            color: Colors.purple.shade100,
          ),
          const SizedBox(width: 16),
          OrderCard(
            title: OrderStatus.preparing.label,
            count: counts.preparing.toString(),
            icon: Icons.remove_circle_outline,
            color: Colors.yellow.shade100,
          ),
          const SizedBox(width: 16),
          OrderCard(
            title: OrderStatus.ready.label,
            count: counts.ready.toString(),
            icon: Icons.local_dining_outlined,
            color: Colors.orange.shade100,
          ),
          const SizedBox(width: 16),
          OrderCard(
            title: OrderStatus.delivered.label,
            count: counts.delivered.toString(),
            icon: Icons.delivery_dining,
            color: Colors.blue.shade100,
          ),
          const SizedBox(width: 16),
          OrderCard(
            title: OrderStatus.completed.label,
            count: counts.completed.toString(),
            icon: Icons.check_circle_outline,
            color: Colors.green.shade100,
          ),
          const SizedBox(width: 16),
          OrderCard(
            title: OrderStatus.cancelled.label,
            count: counts.cancelled.toString(),
            icon: Icons.cancel_outlined,
            color: Colors.red.shade100,
          ),
        ],
      ),
    );
  }
}
