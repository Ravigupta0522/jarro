// ✅ Dashboard Card Widget
import 'package:vfoods/core/models/response_model/admin_order/order_count_response.dart';
import 'package:vfoods/features/admin/orders/controller/admin_order_controller.dart';

import '../../../../../core/helpers/exports.dart';

Widget orderMenuCard(Counts counts) {
  return SingleChildScrollView(
    scrollDirection: Axis.horizontal,
    child: Padding(
      padding: const EdgeInsets.symmetric(horizontal: 10.0),
      child: Row(
        children: [
          OrderCard(
            title: OrderStatus.pending.label,
            count: counts.pending.toString(),
            icon: Icons.access_time,
            color: Colors.purple.shade100,
          ),
          const SizedBox(width: 16),
          OrderCard(
            title: OrderStatus.preparing.label,
            count: counts.preparing.toString(),
            icon: Icons.remove_circle_outline,
            color: Colors.yellow.shade100,
          ),
          const SizedBox(width: 16),
          OrderCard(
            title: OrderStatus.ready.label,
            count: counts.ready.toString(),
            icon: Icons.local_dining_outlined,
            color: Colors.orange.shade100,
          ),
          const SizedBox(width: 16),
          OrderCard(
            title: OrderStatus.delivered.label,
            count: counts.delivered.toString(),
            icon: Icons.delivery_dining,
            color: Colors.blue.shade100,
          ),
          const SizedBox(width: 16),
          OrderCard(
            title: OrderStatus.completed.label,
            count: counts.completed.toString(),
            icon: Icons.check_circle_outline,
            color: Colors.green.shade100,
          ),
          const SizedBox(width: 16),
          OrderCard(
            title: OrderStatus.cancelled.label,
            count: counts.cancelled.toString(),
            icon: Icons.cancel_outlined,
            color: Colors.red.shade100,
          ),
        ],
      ),
    ),
  );
}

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

      return HoverWidget(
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
        builder: (isHovered) {
          return AnimatedShimmer(
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 300),
              curve: Curves.easeInOut,
              transform: isHovered || isSelected
                  ? (Matrix4.identity()
                    ..translate(0.0, -8.0, 0.0)
                    ..scale(1.05))
                  : Matrix4.identity(),
              width: Helpers.isMobile ? 120 : 160,
              padding: EdgeInsets.all(Helpers.isMobile ? 10 : 16),
              decoration: BoxDecoration(
                color: isSelected
                    ? AppColors.primary.withOpacity(0.1)
                    : AppColors.white,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(
                  color: isSelected
                      ? AppColors.primary
                      : (isHovered
                          ? AppColors.primary.withOpacity(0.5)
                          : AppColors.primary.withOpacity(0.3)),
                  width: isSelected || isHovered ? 2 : 1,
                ),
                boxShadow: isSelected || isHovered
                    ? [
                        BoxShadow(
                          color: AppColors.primary.withOpacity(0.25),
                          blurRadius: isHovered ? 20 : 12,
                          spreadRadius: isHovered ? 2 : 0,
                          offset: isHovered
                              ? const Offset(0, 8)
                              : const Offset(0, 4),
                        ),
                        BoxShadow(
                          color: color.withOpacity(0.15),
                          blurRadius: isHovered ? 15 : 8,
                          spreadRadius: isHovered ? 1 : 0,
                          offset: const Offset(0, 2),
                        ),
                      ]
                    : [
                        BoxShadow(
                          color: Colors.black.withOpacity(0.05),
                          blurRadius: 4,
                          offset: const Offset(0, 2),
                        ),
                      ],
              ),
              child: Row(
                children: [
                  AnimatedContainer(
                    duration: const Duration(milliseconds: 300),
                    curve: Curves.easeInOut,
                    child: CircleAvatar(
                      radius: Helpers.isMobile ? 16 : 20,
                      backgroundColor: color,
                      child: AnimatedRotation(
                        turns: isHovered ? 0.05 : 0.0,
                        duration: const Duration(milliseconds: 300),
                        child: Icon(
                          icon,
                          color: isHovered || isSelected
                              ? Colors.black87
                              : Colors.black54,
                          size: Helpers.isMobile
                              ? (isHovered ? 18 : 16)
                              : (isHovered ? 26 : 24),
                        ),
                      ),
                    ),
                  ),
                  SizedBox(width: Helpers.isMobile ? 8 : 12),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        title,
                        style:
                            (Helpers.isMobile ? f12RegularGrey : f14RegularGrey)
                                .copyWith(
                          fontWeight:
                              isSelected ? FontWeight.w600 : FontWeight.normal,
                          color: isHovered || isSelected
                              ? AppColors.black
                              : AppColors.grey,
                        ),
                      ),
                      AnimatedDefaultTextStyle(
                        duration: const Duration(milliseconds: 300),
                        style: (Helpers.isMobile ? f16BoldBlack : f20BoldBlack)
                            .copyWith(
                          fontSize: Helpers.isMobile
                              ? (isHovered ? 17 : 16)
                              : (isHovered ? 22 : 20),
                          color:
                              isSelected ? AppColors.primary : AppColors.black,
                        ),
                        child: Text(count),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          );
        },
      );
    });
  }
}
