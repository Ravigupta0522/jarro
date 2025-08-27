import 'package:vfoods/core/helpers/exports.dart';
import 'package:vfoods/features/orders/admin_order_controller.dart';

class AdminOrderDetailsWidget extends GetView<AdminOrderController> {
  const AdminOrderDetailsWidget({
    super.key,
  });

  @override
  Widget build(BuildContext context) {
    return AppScaffold(
      body: Padding(
        padding: const EdgeInsets.all(15.0),
        child: ListView(
          children: [
            Text(
                "Order ID: ${controller.selectedOrder.value?.orderNumber ?? "-"}",
                style: f18BoldBlack),
            Text(controller.selectedOrder.value?.timeStamp.toString() ?? "-",
                style: f14RegularGrey),
            verticalSpace20,
            _buildCustomerAndCharges(),
            verticalSpace30,
            buttons(),
          ],
        ),
      ),
    );
  }

  Widget _buildCustomerAndCharges() {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Expanded(child: _buildCustomerInfoAndItems()),
        horizontalSpace16,
        Expanded(child: _buildChargesWithProgress()),
      ],
    );
  }

  Widget _buildCustomerInfoAndItems() {
    return Column(
      children: [
        _buildCustomerInfo(),
        verticalSpace10,
        _buildOrderItems(),
        verticalSpace10,
        _buildSpecialInstructions(),
      ],
    );
  }

  Widget _buildCustomerInfo() {
    return Container(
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
          Text(controller.selectedOrder.value?.user?.name ?? "-",
              style: f14SemiboldBlack),
          Text(controller.selectedOrder.value?.user?.mobile ?? "-",
              style: f14RegularGrey),
        ],
      ),
    );
  }

  Widget _buildOrderItems() {
    return Container(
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
              inside: BorderSide(color: Colors.grey.shade300),
            ),
            children: [
              const TableRow(
                children: [
                  Text("Item", style: f14SemiboldBlack),
                  Text("Qty", style: f14SemiboldBlack),
                  Text("Subtotal", style: f14SemiboldBlack),
                ],
              ),
              ...controller.selectedOrder.value!.items!.map((item) {
                final name = item.menuItemId?.name ?? "-";
                final qty = item.quantity ?? 0;
                final price = item.priceAtOrderTime ?? 0;
                return TableRow(
                  children: [
                    Padding(
                      padding: const EdgeInsets.symmetric(vertical: 8),
                      child: Text(name, style: f14RegularGrey),
                    ),
                    Padding(
                      padding: const EdgeInsets.symmetric(vertical: 8),
                      child: Text("$qty", style: f14RegularGrey),
                    ),
                    Padding(
                      padding: const EdgeInsets.symmetric(vertical: 8),
                      child: Text("₹${qty * price}", style: f14RegularGrey),
                    ),
                  ],
                );
              }),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildSpecialInstructions() {
    final specialInstructions =
        controller.selectedOrder.value?.specialInstructions ?? "-";

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        border: Border.all(color: Colors.grey.shade300),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text("Special Instructions", style: f14BoldBlack),
          verticalSpace10,
          Text("-> $specialInstructions"),
        ],
      ),
    );
  }

  Widget _buildChargesWithProgress() {
    final charges = controller.selectedOrder.value?.charges;
    final totalAmount = charges?.grandTotal ?? 0;

    return Column(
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
              _chargeRow("Subtotal", "₹${charges?.subTotal ?? 0}"),
              _chargeRow("Tax", "₹${charges?.taxes ?? 0}"),
              _chargeRow("Discount", "₹${charges?.discount ?? 0}"),
              const Divider(),
              _chargeRow("Grand Total", "₹$totalAmount", isBold: true),
            ],
          ),
        ),
        verticalSpace10,
        OrderStatusProgress(),
      ],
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
}

class OrderStatusProgress extends StatelessWidget {
  final AdminOrderController controller = Get.find<AdminOrderController>();

  OrderStatusProgress({
    super.key,
  });

  @override
  Widget build(BuildContext context) {
    final steps = [
      OrderStatus.pending,
      OrderStatus.preparing,
      OrderStatus.ready,
      OrderStatus.delivered,
    ];

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        border: Border.all(color: Colors.grey.shade300),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text("Order Progress", style: f16BoldBlack),
          verticalSpace10,
          Stack(
            alignment: Alignment.center,
            children: [
              Row(
                children: List.generate(
                  steps.length - 1,
                  (index) => Expanded(
                    child: Container(height: 4, color: Colors.grey.shade300),
                  ),
                ),
              ),
              Row(
                children: List.generate(
                  steps.length - 1,
                  (index) => Expanded(
                    child: Container(
                      height: 4,
                      color: index <
                              steps.indexOf(
                                  controller.selectedOrder.value?.status ??
                                      OrderStatus.pending)
                          ? Colors.green
                          : Colors.grey.shade300,
                    ),
                  ),
                ),
              ),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: steps.map((step) {
                  final index = steps.indexOf(step);
                  final isActive = index <=
                      steps.indexOf(controller.selectedOrder.value?.status ??
                          OrderStatus.pending);

                  return GestureDetector(
                    onTap: () => controller.updateOrderStatus(
                        controller.selectedOrder.value?.id ?? "", step),
                    child: Column(
                      children: [
                        CircleAvatar(
                          radius: 16,
                          backgroundColor:
                              isActive ? Colors.green : Colors.grey.shade400,
                          child: const Icon(Icons.check,
                              color: Colors.white, size: 16),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          step.label,
                          style: TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w500,
                            color: isActive ? Colors.green : Colors.grey,
                          ),
                        ),
                      ],
                    ),
                  );
                }).toList(),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
