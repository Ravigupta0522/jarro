// ✅ Dashboard Card Widget
import 'package:vfoods/features/admin/orders/admin_order_controller.dart';

import '../../../../../core/helpers/exports.dart';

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
      child: AnimatedShimmer(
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
              horizontalSpace12,
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: f14RegularGrey,
                  ),
                  Text(
                    count,
                    style: f20BoldBlack,
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
