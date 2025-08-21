// ✅ Dashboard Card Widget
import 'package:vfoods/features/orders/admin_order_controller.dart';

import '../../../../core/helpers/exports.dart';

class OrderCard extends StatelessWidget {
  final String title, count;
  final IconData icon;
  final Color color;

  const OrderCard(
      {super.key,
      required this.title,
      required this.count,
      required this.icon,
      required this.color});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () {
        final controller = Get.find<AdminOrderController>();
        controller.selectedStatus =
            OrderStatusX.fromString(title.toLowerCase());
        controller.fetchOrders();
      },
      child: Container(
        width: 160,
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
            color: AppColors.white,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: AppColors.primary)),
        child: Row(
          children: [
            CircleAvatar(
              backgroundColor: color,
              child: Icon(icon, color: Colors.black54),
            ),
            const SizedBox(width: 12),
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title,
                    style:
                        const TextStyle(fontSize: 14, color: Colors.black54)),
                Text(count,
                    style: const TextStyle(
                        fontSize: 20, fontWeight: FontWeight.bold)),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
