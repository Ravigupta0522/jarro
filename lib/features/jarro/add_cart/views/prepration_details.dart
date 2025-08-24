import 'package:flutter/material.dart';
import 'package:vfoods/core/common/widgets/sizebox.dart';

class UserOrderDetails extends StatelessWidget {
  final String status;
  final List<Map<String, dynamic>> items;
  final double subTotal;
  final double serviceCharge;
  final double tableCharge;
  final double grandTotal;
  final String specialInstructions;

  const UserOrderDetails({
    super.key,
    required this.status,
    required this.items,
    this.subTotal = 0,
    this.serviceCharge = 0,
    this.tableCharge = 0,
    this.grandTotal = 0,
    this.specialInstructions = "",
  });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Order Details"),
        leading: const BackButton(),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const SizedBox(height: 12),

            // List of items
            Container(
              padding: const EdgeInsets.symmetric(vertical: 5, horizontal: 16),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(12),
                boxShadow: const [
                  BoxShadow(
                    color: Colors.black12,
                    blurRadius: 6,
                    offset: Offset(0, 2),
                  ),
                ],
              ),
              child: ListView.separated(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                itemCount: items.length,
                separatorBuilder: (_, __) => const SizedBox(height: 12),
                itemBuilder: (_, index) {
                  final item = items[index];
                  final name = item['name'] ?? "-";
                  final quantity = item['quantity'] ?? 0;
                  final price = item['price'] ?? 0;
                  final totalPrice = price * quantity;

                  return Row(
                    children: [
                      // Food image
                      ClipRRect(
                        borderRadius: const BorderRadius.only(
                            topLeft: Radius.circular(12),
                            bottomLeft: Radius.circular(12)),
                        child: Container(
                          width: 80,
                          height: 80,
                          color: Colors.grey[200],
                          child: const Icon(
                            Icons.fastfood,
                            size: 40,
                            color: Colors.grey,
                          ),
                        ),
                      ),
                      horizontalSpace15,
                      Expanded(
                        child: Padding(
                          padding: const EdgeInsets.symmetric(vertical: 12),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                name,
                                style: const TextStyle(
                                    fontWeight: FontWeight.bold, fontSize: 16),
                              ),
                              const SizedBox(height: 6),
                              Text('Quantity: $quantity'),
                            ],
                          ),
                        ),
                      ),
                      Text(
                        '₹$totalPrice',
                        style: const TextStyle(
                            fontWeight: FontWeight.bold, fontSize: 16),
                      ),
                    ],
                  );
                },
              ),
            ),

            const SizedBox(height: 16),

            // Special instructions
            if (specialInstructions.isNotEmpty)
              Container(
                padding:
                    const EdgeInsets.symmetric(vertical: 12, horizontal: 16),
                decoration: BoxDecoration(
                  color: Colors.orange.shade50,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Text(
                  "Special Instructions: $specialInstructions",
                  style: const TextStyle(fontSize: 14),
                ),
              ),

            const SizedBox(height: 16),

            // Price Details
            Container(
              padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 16),
              decoration: BoxDecoration(
                color: Colors.orange.shade50,
                borderRadius: BorderRadius.circular(12),
              ),
              child: Column(
                children: [
                  buildPriceRow("Subtotal", "₹$subTotal"),
                  if (serviceCharge > 0)
                    buildPriceRow("Service Charge", "₹$serviceCharge"),
                  if (tableCharge > 0)
                    buildPriceRow("Table Charge", "₹$tableCharge"),
                  const Divider(),
                  buildPriceRow("Total", "₹$grandTotal", bold: true),
                ],
              ),
            ),

            const SizedBox(height: 16),

            // Order Status
            Container(
              width: double.infinity,
              padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 16),
              decoration: BoxDecoration(
                color: Colors.blue.shade50,
                borderRadius: BorderRadius.circular(12),
              ),
              child: Text(
                "Order Status: $status",
                style:
                    const TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget buildPriceRow(String title, String value, {bool bold = false}) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            title,
            style: TextStyle(
                fontWeight: bold ? FontWeight.bold : FontWeight.normal),
          ),
          Text(
            value,
            style: TextStyle(
                fontWeight: bold ? FontWeight.bold : FontWeight.normal),
          ),
        ],
      ),
    );
  }
}
