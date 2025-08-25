import 'package:vfoods/core/helpers/exports.dart';
import 'package:vfoods/core/models/response_model/admin_order/admin_order_response.dart';
import 'package:vfoods/features/orders/admin_order_controller.dart';

class AdminOrderDetailsWidget extends GetView<AdminOrderController> {
  final AdminOrder order;

  const AdminOrderDetailsWidget({super.key, required this.order});

  @override
  Widget build(BuildContext context) {
    return AppScaffold(
      body: Padding(
        padding: const EdgeInsets.all(15.0),
        child: ListView(
          children: [
            buildOrderHeader(),
            verticalSpace20,
            buildCustomerAndChargesSection(),
            verticalSpace30,
            buildActionButtons(),
          ],
        ),
      ),
    );
  }

  /// Order Header: Order ID + Timestamp
  Widget buildOrderHeader() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text("Order ID: ${order.orderNumber ?? "-"}", style: f18BoldBlack),
        Text(order.timeStamp.toString(), style: f14RegularGrey),
      ],
    );
  }

  /// Customer Info + Order Items + Special Instructions + Charges
  Widget buildCustomerAndChargesSection() {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Expanded(child: buildCustomerColumn()),
        horizontalSpace16,
        Expanded(child: buildChargesColumn()),
      ],
    );
  }

  /// Left column: Customer Info + Order Items + Special Instructions
  Widget buildCustomerColumn() {
    return Column(
      children: [
        buildCustomerInfoCard(),
        verticalSpace10,
        buildOrderItemsTable(),
        verticalSpace10,
        buildSpecialInstructions(),
      ],
    );
  }

  Widget buildCustomerInfoCard() {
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
          Text(order.user?.name ?? "-", style: f14SemiboldBlack),
          Text(order.user?.mobile ?? "-", style: f14RegularGrey),
          Text("Table: ${order.tableId?.tableNumber ?? '-'}",
              style: f14RegularGrey),
        ],
      ),
    );
  }

  Widget buildOrderItemsTable() {
    final items = order.items ?? [];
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
              ...items.map(buildOrderItemRow),
            ],
          ),
        ],
      ),
    );
  }

  TableRow buildOrderItemRow(item) {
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
  }

  Widget buildSpecialInstructions() {
    final instructions = order.specialInstructions ?? "-";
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
          Text("-> $instructions"),
        ],
      ),
    );
  }

  /// Right column: Charges
  Widget buildChargesColumn() {
    final charges = order.charges;
    final totalAmount = charges?.grandTotal ?? 0;
    return Container(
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
    );
  }

  /// Bottom Buttons
  Widget buildActionButtons() {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceEvenly,
      children: [
        Expanded(
            child: PrimaryButton(onPressed: () {}, text: "Generate Invoice")),
        horizontalSpace16,
        Expanded(
            child: OutlinedPrimaryButton(
                onPressed: () {}, text: "Generate & Share")),
        horizontalSpace16,
        Expanded(
            child: PrimaryButton(
                onPressed: () {},
                text: "Generate & Print",
                backgroundColor: AppColors.green)),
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
