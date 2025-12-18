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
    final controller = Get.find<AdminOrderController>();
    final status = OrderStatusX.fromString(title.toLowerCase());

    return Obx(() {
      final isSelected = controller.selectedStatus.value == status;

      return GestureDetector(
        onTap: () {
          // Toggle logic: if already selected, deselect; otherwise select
          if (isSelected) {
            controller.selectedStatus.value = null;
            // Reset dropdown filter to "All Status" when deselecting card
            controller.selectedStatusFilter.value = "All Status";
          } else {
            controller.selectedStatus.value = status;
            // Clear dropdown filter when using card filter
            controller.selectedStatusFilter.value = "All Status";
          }
          controller.fetchOrders();
        },
        child: AnimatedShimmer(
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 200),
            width: 160,
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: isSelected
                  ? AppColors.primary.withOpacity(0.1)
                  : AppColors.white,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(
                color: isSelected
                    ? AppColors.primary
                    : AppColors.primary.withOpacity(0.3),
                width: isSelected ? 2 : 1,
              ),
              boxShadow: isSelected
                  ? [
                      BoxShadow(
                        color: AppColors.primary.withOpacity(0.2),
                        blurRadius: 8,
                        offset: const Offset(0, 2),
                      )
                    ]
                  : null,
            ),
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
                      style: f14RegularGrey.copyWith(
                        fontWeight:
                            isSelected ? FontWeight.w600 : FontWeight.normal,
                      ),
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
    });
  }
}
