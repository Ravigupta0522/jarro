import 'package:vfoods/core/helpers/exports.dart';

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
      backgroundColor: Colors.grey.shade100,
      appBar: AppBar(
        elevation: 0,
        backgroundColor: Colors.deepOrange,
        foregroundColor: Colors.white,
        title: const Text("Prepration Details"),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            // --- Order Status Banner ---
            Container(
              width: double.infinity,
              padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 18),
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: [Colors.deepOrange, Colors.orange.shade400],
                ),
                borderRadius: BorderRadius.circular(14),
              ),
              child: Row(
                children: [
                  const Icon(Icons.receipt_long, color: Colors.white, size: 28),
                  horizontalSpace15,
                  Expanded(
                    child: Text(
                      "Your order is currently: $status",
                      style: const TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w600,
                        color: Colors.white,
                      ),
                    ),
                  )
                ],
              ),
            ),

            const SizedBox(height: 20),

            // --- Ordered Items ---
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(14),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.05),
                    blurRadius: 8,
                    offset: const Offset(0, 3),
                  ),
                ],
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    "Ordered Items",
                    style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                        color: Colors.black87),
                  ),
                  const SizedBox(height: 12),
                  ListView.separated(
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    itemCount: items.length,
                    separatorBuilder: (_, __) =>
                        Divider(color: Colors.grey.shade300),
                    itemBuilder: (_, index) {
                      final item = items[index];
                      final name = item['name'] ?? "-";
                      final quantity = item['quantity'] ?? 0;
                      final price = item['price'] ?? 0;
                      final totalPrice = price * quantity;

                      return Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          ClipRRect(
                            borderRadius: BorderRadius.circular(8),
                            child: Container(
                              width: 60,
                              height: 60,
                              color: Colors.grey[200],
                              child: const Icon(Icons.fastfood,
                                  size: 30, color: Colors.grey),
                            ),
                          ),
                          horizontalSpace15,
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  name,
                                  style: const TextStyle(
                                      fontWeight: FontWeight.w600,
                                      fontSize: 16),
                                ),
                                const SizedBox(height: 4),
                                Text("Qty: $quantity",
                                    style:
                                        TextStyle(color: Colors.grey.shade600)),
                              ],
                            ),
                          ),
                          Text(
                            "₹$totalPrice",
                            style: const TextStyle(
                                fontWeight: FontWeight.bold, fontSize: 16),
                          )
                        ],
                      );
                    },
                  )
                ],
              ),
            ),

            const SizedBox(height: 20),

            // --- Special Instructions ---
            if (specialInstructions.isNotEmpty)
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color: Colors.yellow.shade50,
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(color: Colors.yellow.shade200),
                ),
                child: Row(
                  children: [
                    const Icon(Icons.notes, color: Colors.orange),
                    horizontalSpace15,
                    Expanded(
                      child: Text(
                        specialInstructions,
                        style: const TextStyle(fontSize: 15),
                      ),
                    )
                  ],
                ),
              ),

            const SizedBox(height: 20),

            // --- Price Summary ---
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(14),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.05),
                    blurRadius: 8,
                    offset: const Offset(0, 3),
                  ),
                ],
              ),
              child: Column(
                children: [
                  buildPriceRow("Subtotal", "₹$subTotal"),
                  if (serviceCharge > 0)
                    buildPriceRow("Service Charge", "₹$serviceCharge"),
                  if (tableCharge > 0)
                    buildPriceRow("Table Charge", "₹$tableCharge"),
                  const Divider(),
                  buildPriceRow("Grand Total", "₹$grandTotal", bold: true),
                ],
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
          Text(title,
              style: TextStyle(
                fontSize: 15,
                color: Colors.black87,
                fontWeight: bold ? FontWeight.w700 : FontWeight.w500,
              )),
          Text(value,
              style: TextStyle(
                fontSize: 15,
                color: bold ? Colors.deepOrange : Colors.black87,
                fontWeight: bold ? FontWeight.w700 : FontWeight.w500,
              )),
        ],
      ),
    );
  }
}
