import 'package:vfoods/core/helpers/exports.dart';
import 'package:vfoods/features/admin/invoice/controller/invoice_controller.dart';
import 'package:vfoods/features/admin/orders/admin_order_controller.dart';
import 'package:vfoods/features/admin/invoice/create_invoice.dart';

class AdminOrderDetailsWidget extends GetView<AdminOrderController> {
  const AdminOrderDetailsWidget({super.key});

  @override
  Widget build(BuildContext context) {
    return AppScaffold(
      body: Padding(
        padding: const EdgeInsets.all(15.0),
        child: AnimatedShimmer(
          child: ListView(
            children: [
              _buildOrderHeader(),
              verticalSpace20,
              _buildCustomerAndCharges(),
              verticalSpace30,
              _buildActionButtons(),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildOrderHeader() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          "Order ID: ${controller.selectedOrder.value?.orderNumber ?? "-"}",
          style: f18BoldPrimary,
        ),
        Text(
          Helpers.format(
            controller.selectedOrder.value?.timeStamp?.orderedAt,
            pattern: "dd MMM yyyy, hh:mm a",
          ),
          style: f14RegularGrey,
        ),
      ],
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
    final user = controller.selectedOrder.value?.user;
    return _cardWrapper(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text("Customer Info", style: f16BoldPrimary),
          verticalSpace5,
          Text(user?.name ?? "-", style: f14SemiboldBlack),
          verticalSpace5,
          Text(user?.mobile ?? "-", style: f14RegularGrey),
        ],
      ),
    );
  }

  Widget _buildOrderItems() {
    return _cardWrapper(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text("Order Items", style: f16BoldPrimary),
          verticalSpace10,
          Table(
            columnWidths: const {
              0: FlexColumnWidth(2),
              1: FlexColumnWidth(1),
              2: FlexColumnWidth(1),
            },
            border: const TableBorder.symmetric(
              inside: BorderSide(color: AppColors.grey300),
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
                    _tableCell(name),
                    _tableCell("$qty"),
                    _tableCell("₹${qty * price}"),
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
    final instructions =
        controller.selectedOrder.value?.specialInstructions ?? "-";
    return _cardWrapper(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text("Special Instructions", style: f14BoldPrimary),
          verticalSpace10,
          Text("-> $instructions", style: f14RegularGrey),
        ],
      ),
    );
  }

  Widget _buildChargesWithProgress() {
    final charges = controller.selectedOrder.value?.charges;
    final totalAmount = charges?.grandTotal ?? 0;

    return Column(
      children: [
        _cardWrapper(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text("Charges", style: f16BoldPrimary),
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

  Widget _buildActionButtons() {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceEvenly,
      children: [
        Expanded(
          child: PrimaryButton(
            onPressed: () {
              Get.to(() => const CreateInvoiceScreen(),
                  binding: BindingsBuilder.put(() => InvoiceController()));
            },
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

  /// ----------------- Helpers -----------------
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

  Widget _tableCell(String text) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Text(text, style: f14RegularGrey),
    );
  }

  Widget _cardWrapper({required Widget child}) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        border: Border.all(color: AppColors.grey300),
        borderRadius: BorderRadius.circular(12),
      ),
      child: child,
    );
  }
}

class OrderStatusProgress extends StatelessWidget {
  final AdminOrderController controller = Get.find<AdminOrderController>();

  OrderStatusProgress({super.key});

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
        border: Border.all(color: AppColors.grey300),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text("Order Progress", style: f16BoldPrimary),
          verticalSpace10,
          Stack(
            alignment: Alignment.center,
            children: [
              Row(
                children: List.generate(
                  steps.length - 1,
                  (index) => Expanded(
                    child: Container(height: 4, color: AppColors.grey300),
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
                                    OrderStatus.pending,
                              )
                          ? AppColors.green
                          : AppColors.grey300,
                    ),
                  ),
                ),
              ),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: steps.map((step) {
                  final index = steps.indexOf(step);
                  final isActive = index <=
                      steps.indexOf(
                        controller.selectedOrder.value?.status ??
                            OrderStatus.pending,
                      );

                  return GestureDetector(
                    onTap: () => controller.updateOrderStatus(
                      controller.selectedOrder.value?.id ?? "",
                      step,
                    ),
                    child: Column(
                      children: [
                        CircleAvatar(
                          radius: 16,
                          backgroundColor:
                              isActive ? AppColors.green : AppColors.grey400,
                          child: const Icon(Icons.check,
                              color: Colors.white, size: 16),
                        ),
                        verticalSpace5,
                        Text(
                          step.label,
                          style: TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w500,
                            color:
                                isActive ? AppColors.green : AppColors.grey400,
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
