import 'package:flutter/material.dart';
import 'package:vfoods/core/models/response_model/admin_order/admin_order_response.dart';

class AdminOrderDetails extends StatelessWidget {
  final AdminOrder order;

  const AdminOrderDetails({super.key, required this.order});

  @override
  Widget build(BuildContext context) {
    final items = order.items ?? [];
    final totalAmount = order.charges?.grandTotal ?? 0;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Order Details'),
        centerTitle: true,
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          children: [
            // Order Info
            Align(
              alignment: Alignment.centerLeft,
              child: Text(
                'Order ID: ${order.orderNumber ?? "-"}',
                style:
                    const TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
              ),
            ),
            const SizedBox(height: 8),
            Align(
              alignment: Alignment.centerLeft,
              child: Text(
                'Customer: ${order.user?.name ?? "-"} (${order.user?.mobile ?? "-"})',
                style: const TextStyle(fontSize: 14),
              ),
            ),
            const SizedBox(height: 8),
            Align(
              alignment: Alignment.centerLeft,
              child: Text(
                'Status: ${order.status ?? "-"}',
                style: TextStyle(
                  fontWeight: FontWeight.bold,
                  color: order.status == "pending"
                      ? Colors.orange
                      : order.status == "completed"
                          ? Colors.green
                          : Colors.blue,
                ),
              ),
            ),
            const SizedBox(height: 16),

            // Items list
            Expanded(
              child: ListView.separated(
                itemCount: items.length,
                separatorBuilder: (_, __) => const Divider(),
                itemBuilder: (context, index) {
                  final item = items[index];
                  final name = item.menuItemId?.name ?? "-";
                  final quantity = item.quantity ?? 0;
                  final price = item.priceAtOrderTime ?? 0;
                  final totalPrice = price * quantity;

                  return Card(
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                    elevation: 2,
                    child: ListTile(
                      leading: const Icon(Icons.fastfood, size: 40),
                      title: Text(name),
                      subtitle: Text('Quantity: $quantity'),
                      trailing: Text('₹$totalPrice'),
                    ),
                  );
                },
              ),
            ),

            // Total Amount
            Container(
              padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 16),
              decoration: BoxDecoration(
                color: Colors.grey[200],
                borderRadius: BorderRadius.circular(12),
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Text(
                    'Total Amount',
                    style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
                  ),
                  Text(
                    '₹$totalAmount',
                    style: const TextStyle(
                        fontWeight: FontWeight.bold, fontSize: 16),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
