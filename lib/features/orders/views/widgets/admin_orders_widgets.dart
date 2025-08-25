import 'package:vfoods/core/helpers/exports.dart';
import 'package:vfoods/core/models/response_model/admin_order/order_count_response.dart';
import 'package:vfoods/features/orders/admin_order_controller.dart';
import 'package:vfoods/features/orders/views/widgets/order_card_widget.dart';
import 'package:vfoods/features/orders/views/widgets/order_search_bar_widget.dart';
import 'package:vfoods/features/orders/views/widgets/order_table_widget.dart';

class AdminOrdersWidgets extends GetView<AdminOrderController> {
  const AdminOrdersWidgets({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(8.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              buildTopOrderStatusButtons(),
              verticalSpace20,
              buildOrderSearchBar(),
              verticalSpace20,
              buildOrderTable(),
            ],
          ),
        ),
      ),
      bottomNavigationBar: buildPaginationWidget(),
    );
  }

  ///  method for Order Search Bar
  OrderSearchBarWidget buildOrderSearchBar() => const OrderSearchBarWidget();

  ///  method for Top Order Status Buttons
  Widget buildTopOrderStatusButtons() {
    return Obx(() {
      final counts = controller.orderCounts.value;

      if (counts == null) {
        return const Center(child: CircularProgressIndicator());
      }

      return buildOrderStatusRow(counts);
    });
  }

  ///  method for Order Table
  Expanded buildOrderTable() {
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

  ///  method for Pagination Widget
  Widget buildPaginationWidget() {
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

  ///  method for horizontal order status cards
  Widget buildOrderStatusRow(Counts counts) {
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      child: Row(
        children: [
          buildOrderStatusCard(
            title: OrderStatus.pending.label,
            count: counts.pending.toString(),
            icon: Icons.access_time,
            color: Colors.purple.shade100,
          ),
          const SizedBox(width: 16),
          buildOrderStatusCard(
            title: OrderStatus.preparing.label,
            count: counts.preparing.toString(),
            icon: Icons.remove_circle_outline,
            color: Colors.yellow.shade100,
          ),
          const SizedBox(width: 16),
          buildOrderStatusCard(
            title: OrderStatus.ready.label,
            count: counts.ready.toString(),
            icon: Icons.local_dining_outlined,
            color: Colors.orange.shade100,
          ),
          const SizedBox(width: 16),
          buildOrderStatusCard(
            title: OrderStatus.delivered.label,
            count: counts.delivered.toString(),
            icon: Icons.delivery_dining,
            color: Colors.blue.shade100,
          ),
          const SizedBox(width: 16),
          buildOrderStatusCard(
            title: OrderStatus.completed.label,
            count: counts.completed.toString(),
            icon: Icons.check_circle_outline,
            color: Colors.green.shade100,
          ),
          const SizedBox(width: 16),
          buildOrderStatusCard(
            title: OrderStatus.cancelled.label,
            count: counts.cancelled.toString(),
            icon: Icons.cancel_outlined,
            color: Colors.red.shade100,
          ),
        ],
      ),
    );
  }

  /// method for individual order status card
  Widget buildOrderStatusCard({
    required String title,
    required String count,
    required IconData icon,
    required Color color,
  }) {
    return OrderCard(
      title: title,
      count: count,
      icon: icon,
      color: color,
    );
  }
}
