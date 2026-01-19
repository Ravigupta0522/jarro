import 'package:vfoods/core/helpers/exports.dart';
import 'package:vfoods/core/models/response_model/user_order/socket_order_model.dart';
import 'package:vfoods/features/admin/orders/controller/admin_order_controller.dart';
import 'package:vfoods/features/admin/orders/orders.dart';

class NewOrderDialogWidget extends StatefulWidget {
  const NewOrderDialogWidget({super.key, required this.order});
  final SocketOrderModel order;

  @override
  State<NewOrderDialogWidget> createState() => _NewOrderDialogWidgetState();
}

class _NewOrderDialogWidgetState extends State<NewOrderDialogWidget> {
  @override
  Widget build(BuildContext context) {
    return Dialog(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
      elevation: 0,
      backgroundColor: Colors.transparent,
      child: SizedBox(
        width: 400,
        child: Container(
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(20),
          ),
          child: ConstrainedBox(
            constraints: BoxConstraints(
              maxHeight: Helpers.height * 0.7, // dialog max 70% height
            ),
            child: Column(
              children: [
                // ❌ Close Button
                Align(
                  alignment: Alignment.topRight,
                  child: IconButton(
                    icon: const Icon(Icons.close, color: Colors.grey),
                    onPressed: () => Get.back(),
                    padding: EdgeInsets.zero,
                    constraints: const BoxConstraints(),
                  ),
                ),
                // 🔼 Scrollable Content
                Expanded(
                  child: SingleChildScrollView(
                    child: Column(
                      children: [
                        // 🛒 Order Icon
                        CircleAvatar(
                          radius: 40,
                          backgroundColor: Colors.orange.shade100,
                          child: Icon(
                            Icons.shopping_bag,
                            size: 40,
                            color: Colors.orange.shade800,
                          ),
                        ),
                        verticalSpace15,

                        if (widget.order.tableNumber != null)
                          Container(
                            padding: const EdgeInsets.all(8),
                            decoration: BoxDecoration(
                              color: AppColors.primary.withOpacity(0.1),
                              borderRadius: BorderRadius.circular(12),
                            ),
                            child: Text(
                              "Table: ${widget.order.tableNumber}",
                              style: f16BoldPrimary,
                            ),
                          ),
                        if (widget.order.tableNumber != null) verticalSpace8,

                        // 📝 Title
                        Text(
                          widget.order.message ?? "New Order",
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            fontSize: 20,
                            fontWeight: FontWeight.bold,
                            color: Colors.orange.shade900,
                          ),
                        ),
                        verticalSpace10,

                        // Total Price - Always Visible
                        Container(
                          padding: const EdgeInsets.all(15),
                          decoration: BoxDecoration(
                            color: Colors.green.shade50,
                            borderRadius: BorderRadius.circular(12),
                            border: Border.all(color: Colors.green.shade200),
                          ),
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              const Text(
                                "Total Amount",
                                style: f16BoldBlack,
                              ),
                              Text(
                                "₹${widget.order.totalAmount ?? 0}",
                                style: f16BoldBlack.copyWith(
                                    color: AppColors.green),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(height: 15),

                        ExpansionTile(
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                          collapsedBackgroundColor: Colors.grey.shade100,
                          backgroundColor: Colors.grey.shade50,
                          title: Text(
                              "View Products (${widget.order.items?.length ?? 0})",
                              style: f16BoldGrey),
                          children: [
                            ListView.separated(
                              shrinkWrap: true,
                              physics: const NeverScrollableScrollPhysics(),
                              itemCount: widget.order.items?.length ?? 0,
                              separatorBuilder: (_, __) =>
                                  const Divider(height: 1),
                              itemBuilder: (context, index) {
                                var item = widget.order.items![index];

                                return ListTile(
                                  dense: true,
                                  title: Text(
                                      item.menuName?.capitalizeFirstLetter() ??
                                          'Unknown',
                                      style: f16BoldBlack),
                                  subtitle: Row(
                                    children: [
                                      Text(
                                        "Qty: ${item.quantity ?? 0}${item.variantLabel != null ? ' / ${item.variantLabel!.capitalizeFirstLetter()}' : ''}",
                                      ),
                                    ],
                                  ),
                                  trailing: Text(
                                    "₹${item.priceAtOrderTime ?? 0}",
                                    style: f12BoldBlack,
                                  ),
                                );
                              },
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ),

                verticalSpace15,

                // 🔽 Fixed Buttons at Bottom
                Row(
                  children: [
                    Expanded(
                      flex: 2,
                      child: PrimaryButton(
                        backgroundColor: AppColors.green,
                        onPressed: () {
                          Get.back();
                          Get.find<AdminOrderController>().updateOrderStatus(
                              widget.order.orderId!, OrderStatus.preparing);

                          // Refresh orders to get complete data from backend
                          Get.find<AdminOrderController>()
                              .fetchOrders(showLoading: false);

                          // Update drawer selection
                          Get.find<DashboardController>()
                              .selectedScreen(HomeScreenType.order);

                          Get.to(() => const OrdersScreen(),
                              binding: BindingsBuilder.put(
                                  () => AdminOrderController()));
                        },
                        text: "Accept",
                      ),
                    ),
                    horizontalSpace10,
                    Expanded(
                      flex: 1,
                      child: PrimaryButton(
                        backgroundColor: AppColors.red,
                        onPressed: () {
                          Get.back();
                          Get.find<AdminOrderController>().updateOrderStatus(
                              widget.order.orderId!, OrderStatus.cancelled);

                          // Refresh orders to get complete data from backend
                          Get.find<AdminOrderController>()
                              .fetchOrders(showLoading: false);
                        },
                        text: "Reject",
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
