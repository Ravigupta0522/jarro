import 'package:vfoods/core/models/response_model/user_order/socket_user_model.dart';

import '../../../../core/helpers/exports.dart';

class OrderStatusDialog extends StatelessWidget {
  const OrderStatusDialog({super.key, required this.order});
  final SocketUserOrderStatus order;

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Text(
        'Order Status Update',
        style: TextStyle(fontWeight: FontWeight.bold),
      ),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _buildDialogRow('Order Number:', order.orderNumber ?? 'N/A',
              singleLine: true),
          const SizedBox(height: 8),
          _buildDialogRow('Status:', order.status!.label),
          const SizedBox(height: 8),
          _buildDialogRow('Table:', order.tableNumber ?? 'N/A'),
          const SizedBox(height: 8),
          _buildDialogRow('Amount:', '₹${order.amount ?? 0}'),
          if (order.message != null && order.message!.isNotEmpty) ...[
            const SizedBox(height: 8),
            _buildDialogRow('Message:', order.message!),
          ],
          if (order.timestamp != null) ...[
            const SizedBox(height: 8),
            _buildDialogRow(
                'Time:', Helpers.format(order.timestamp!, pattern: 'h:mm a')),
          ],
        ],
      ),
      actions: [
        TextButton(
          onPressed: () => Get.back(),
          child: const Text('Close'),
        ),
        ElevatedButton(
          onPressed: () {
            Get.back();
            // Navigate to order details if needed
            // Get.toNamed('/order-details', arguments: order);
          },
          child: const Text('View Details'),
        ),
      ],
    );
  }

  String _formatDateTime(DateTime dateTime) {
    return '${dateTime.day}/${dateTime.month}/${dateTime.year} ${dateTime.hour}:${dateTime.minute.toString().padLeft(2, '0')}';
  }

  Widget _buildDialogRow(String label, String value,
      {bool singleLine = false}) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SizedBox(
          width: 100,
          child: Text(
            label,
            style: const TextStyle(
              fontWeight: FontWeight.w600,
              color: Colors.grey,
            ),
          ),
        ),
        Expanded(
          child: Text(
            value,
            style: const TextStyle(fontWeight: FontWeight.w500),
            overflow: singleLine ? TextOverflow.ellipsis : TextOverflow.visible,
          ),
        ),
      ],
    );
  }
}
