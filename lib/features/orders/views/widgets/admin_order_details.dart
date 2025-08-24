import 'package:vfoods/core/helpers/exports.dart';
import 'package:vfoods/core/models/response_model/admin_order/admin_order_response.dart';
import 'package:vfoods/features/orders/admin_order_controller.dart';

class AdminOrderDetailsWidget extends GetView<AdminOrderController> {
  final AdminOrder order;

  const AdminOrderDetailsWidget({super.key, required this.order});

  @override
  Widget build(BuildContext context) {
    final items = order.items ?? [];
    final charges = order.charges;
    final totalAmount = charges?.grandTotal ?? 0;
    final specialInstructions = order.specialInstructions ?? "-";

    return AppScaffold(
      body: Padding(
        padding: const EdgeInsets.all(15.0),
        child: ListView(children: [
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisAlignment: MainAxisAlignment.start,
            children: [
              Text("Order ID: ${order.orderNumber ?? "-"}",
                  style: f18BoldBlack),
              // Date + Time
              Text(
                order.timeStamp.toString(),
                style: f14RegularGrey,
              ),
              verticalSpace20,

              // Customer Info + Charges side by side
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Customer Info
                  Expanded(
                    child: Column(
                      children: [
                        Container(
                          width: double.infinity,
                          padding: const EdgeInsets.all(16),
                          decoration: BoxDecoration(
                            border: Border.all(color: AppColors.grey400),
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const Text("Customer Info", style: f16BoldBlack),
                              verticalSpace10,
                              Text(order.user?.name ?? "-",
                                  style: f14SemiboldBlack),
                              Text(order.user?.mobile ?? "-",
                                  style: f14RegularGrey),
                              Text(
                                  "Table: ${order.tableId?.tableNumber ?? '-'}",
                                  style: f14RegularGrey),
                            ],
                          ),
                        ),
                        verticalSpace10,
                        Container(
                          width: double.infinity,
                          padding: const EdgeInsets.all(16),
                          decoration: BoxDecoration(
                            border: Border.all(color: Colors.grey.shade300),
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const Text("Order Items", style: f16BoldBlack),
                              verticalSpace10,
                              Table(
                                columnWidths: const {
                                  0: FlexColumnWidth(2),
                                  1: FlexColumnWidth(1),
                                  2: FlexColumnWidth(1),
                                },
                                border: TableBorder.symmetric(
                                  inside:
                                      BorderSide(color: Colors.grey.shade300),
                                ),
                                children: [
                                  const TableRow(
                                    children: [
                                      Text("Item", style: f14SemiboldBlack),
                                      Text("Qty", style: f14SemiboldBlack),
                                      Text("Subtotal", style: f14SemiboldBlack),
                                    ],
                                  ),
                                  ...items.map((item) {
                                    final name = item.menuItemId?.name ?? "-";
                                    final qty = item.quantity ?? 0;
                                    final price = item.priceAtOrderTime ?? 0;
                                    return TableRow(
                                      children: [
                                        Padding(
                                          padding: const EdgeInsets.symmetric(
                                              vertical: 8),
                                          child:
                                              Text(name, style: f14RegularGrey),
                                        ),
                                        Padding(
                                          padding: const EdgeInsets.symmetric(
                                              vertical: 8),
                                          child: Text("$qty",
                                              style: f14RegularGrey),
                                        ),
                                        Padding(
                                          padding: const EdgeInsets.symmetric(
                                              vertical: 8),
                                          child: Text("₹${qty * price}",
                                              style: f14RegularGrey),
                                        ),
                                      ],
                                    );
                                  }),
                                ],
                              ),
                            ],
                          ),
                        ),
                        verticalSpace10,
                        Container(
                          width: double.infinity,
                          padding: const EdgeInsets.all(16),
                          decoration: BoxDecoration(
                            border: Border.all(color: Colors.grey.shade300),
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const Text("Special Instructions",
                                  style: f14BoldBlack),
                              verticalSpace10,
                              Text("-> ${specialInstructions.toString()}")
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),

                  horizontalSpace16,
                  // Charges
                  Expanded(
                    child: Column(
                      children: [
                        Container(
                          padding: const EdgeInsets.all(16),
                          decoration: BoxDecoration(
                            border: Border.all(color: Colors.grey.shade300),
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const Text("Charges", style: f16BoldBlack),
                              verticalSpace10,
                              _chargeRow(
                                  "Subtotal", "₹${charges?.subTotal ?? 0}"),
                              _chargeRow("Tax", "₹${charges?.taxes ?? 0}"),
                              _chargeRow(
                                  "Discount", "₹${charges?.discount ?? 0}"),
                              const Divider(),
                              _chargeRow("Grand Total", "₹$totalAmount",
                                  isBold: true),
                            ],
                          ),
                        ),
                        verticalSpace10,
                        // buildOrderProgress(order.status)
                      ],
                    ),
                  ),
                ],
              ),

              verticalSpace20,

              // Order Items

              verticalSpace30,

              // Bottom Action Buttons
              buttons(),
            ],
          ),
        ]),
      ),
    );
  }

  Widget buildOrderProgress(String status) {
    int _getStatusIndex() {
      switch (status) {
        case "pending":
          return 0;
        case "preparing":
          return 1;
        case "ready":
          return 2;
        case "completed":
          return 3;
        default:
          return 0;
      }
    }

    final currentIndex = _getStatusIndex();
    final steps = ["Pending", "Preparing", "Ready", "Delivered"];

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        border: Border.all(color: Colors.grey.shade300),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text("Order Progress", style: f16BoldBlack),
          verticalSpace20,

          // Stepper UI
          Stack(
            alignment: Alignment.center,
            children: [
              // Grey line (background)
              Row(
                children: List.generate(
                  steps.length - 1,
                  (index) => Expanded(
                    child: Container(
                      height: 4,
                      color: Colors.grey.shade300,
                    ),
                  ),
                ),
              ),

              // Green line (progress)
              Row(
                children: List.generate(
                  steps.length - 1,
                  (index) => Expanded(
                    child: Container(
                      height: 4,
                      color: index < currentIndex
                          ? Colors.green
                          : Colors.grey.shade300,
                    ),
                  ),
                ),
              ),

              // Steps (circle + text)
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: List.generate(
                  steps.length,
                  (index) => Column(
                    children: [
                      CircleAvatar(
                        radius: 12,
                        backgroundColor: index <= currentIndex
                            ? Colors.green
                            : Colors.grey.shade400,
                        child: const Icon(
                          Icons.check,
                          size: 14,
                          color: Colors.white,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        steps[index],
                        style: TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w500,
                          color: index <= currentIndex
                              ? Colors.green
                              : Colors.grey,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Row buttons() {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceEvenly,
      children: [
        Expanded(
          child: PrimaryButton(
            onPressed: () {},
            text: "Generate Invoice",
          ),
        ),
        horizontalSpace16,
        Expanded(
          child: OutlinedPrimaryButton(
            onPressed: () {},
            text: "Generate & Share",
          ),
        ),
        horizontalSpace16,
        Expanded(
          child: PrimaryButton(
            onPressed: () {},
            text: "Generate & Print",
            backgroundColor: AppColors.green,
          ),
        ),
      ],
    );
  }

  Widget _chargeRow(String title, String value, {bool isBold = false}) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(title, style: isBold ? f14SemiboldBlack : f14RegularGrey),
          Text(value, style: isBold ? f14SemiboldBlack : f14RegularGrey),
        ],
      ),
    );
  }

  Widget _statusStep(String title, bool active) {
    return Column(
      children: [
        CircleAvatar(
          radius: 8,
          backgroundColor: active ? AppColors.primary : Colors.grey.shade300,
        ),
        verticalSpace5,
        Text(title, style: f13RegularGrey),
      ],
    );
  }
}
