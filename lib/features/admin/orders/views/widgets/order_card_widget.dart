// ✅ Dashboard Card Widget
import 'package:google_fonts/google_fonts.dart';
import 'package:vfoods/core/models/response_model/admin_order/order_count_response.dart';
import 'package:vfoods/features/admin/orders/controller/admin_order_controller.dart';

import '../../../../../core/helpers/exports.dart';

Widget orderMenuCard(Counts counts) {
  return SingleChildScrollView(
    scrollDirection: Axis.horizontal,
    physics: const BouncingScrollPhysics(),
    child: Padding(
      padding: const EdgeInsets.symmetric(horizontal: 10.0),
      child: Row(
        children: [
          OrderCard(
            title: OrderStatus.pending.label,
            count: counts.pending.toString(),
            icon: Icons.access_time_rounded,
            color: Colors.purple,
            bgColor: Colors.purple.shade50,
          ),
          horizontalSpace10,
          OrderCard(
            title: OrderStatus.preparing.label,
            count: counts.preparing.toString(),
            icon: Icons.restaurant_menu_rounded,
            color: Colors.orange,
            bgColor: Colors.orange.shade50,
          ),
          horizontalSpace10,
          OrderCard(
            title: OrderStatus.ready.label,
            count: counts.ready.toString(),
            icon: Icons.dinner_dining_rounded,
            color: Colors.pink,
            bgColor: Colors.pink.shade50,
          ),
          horizontalSpace10,
          OrderCard(
            title: OrderStatus.delivered.label,
            count: counts.delivered.toString(),
            icon: Icons.delivery_dining_rounded,
            color: Colors.blue,
            bgColor: Colors.blue.shade50,
          ),
          horizontalSpace10,
          OrderCard(
            title: OrderStatus.completed.label,
            count: counts.completed.toString(),
            icon: Icons.check_circle_rounded,
            color: Colors.green,
            bgColor: Colors.green.shade50,
          ),
          horizontalSpace10,
          OrderCard(
            title: OrderStatus.cancelled.label,
            count: counts.cancelled.toString(),
            icon: Icons.cancel_rounded,
            color: Colors.red,
            bgColor: Colors.red.shade50,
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
  final Color bgColor;

  const OrderCard({
    super.key,
    required this.title,
    required this.count,
    required this.icon,
    required this.color,
    required this.bgColor,
  });

  @override
  Widget build(BuildContext context) {
    final controller = Get.find<AdminOrderController>();
    final status = OrderStatusX.fromString(title.toLowerCase());

    return Obx(() {
      final isSelected = controller.selectedStatus.value == status;

      return HoverWidget(
        onTap: () {
          if (isSelected) {
            controller.selectedStatus.value = null;
            controller.selectedStatusFilter.value = AppStrings.allStatus;
          } else {
            controller.selectedStatus.value = status;
            controller.selectedStatusFilter.value = AppStrings.allStatus;
          }
          controller.fetchOrders();
        },
        builder: (isHovered) {
          return AnimatedContainer(
            duration: const Duration(milliseconds: 200),
            curve: Curves.easeOut,
            width: Helpers.isMobile ? 135 : 160,
            transform: isHovered
                ? (Matrix4.identity()..translate(0.0, -4.0, 0.0))
                : Matrix4.identity(),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(10),
              border: Border.all(
                color:
                    isSelected ? color.withOpacity(0.5) : Colors.grey.shade200,
                width: isSelected ? 1.5 : 1,
              ),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withOpacity(isHovered ? 0.08 : 0.02),
                  blurRadius: isHovered ? 10 : 4,
                  offset: Offset(0, isHovered ? 4 : 2),
                )
              ],
            ),
            child: ClipRRect(
              borderRadius: BorderRadius.circular(10),
              child: Stack(
                children: [
                  // Left Color Bar
                  Positioned(
                    left: 0,
                    top: 0,
                    bottom: 0,
                    width: 5,
                    child: Container(color: color),
                  ),
                  // Content
                  Padding(
                    padding: const EdgeInsets.only(
                        left: 15, right: 10, top: 10, bottom: 10),
                    child: Row(
                      children: [
                        // Icon Box
                        Container(
                          padding: const EdgeInsets.all(8),
                          decoration: BoxDecoration(
                            color: const Color(0xFFF3F4F6), // Light cool grey
                            borderRadius: BorderRadius.circular(6),
                          ),
                          child:
                              Icon(icon, color: Colors.grey.shade600, size: 18),
                        ),
                        const SizedBox(width: 10),
                        // Text Content
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Text(
                                title,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: GoogleFonts.dmSans(
                                  fontSize: 12,
                                  fontWeight: FontWeight.w600,
                                  color: Colors.grey.shade600,
                                ),
                              ),
                              const SizedBox(height: 2),
                              Text(
                                count,
                                style: GoogleFonts.dmSans(
                                  fontSize: 18,
                                  fontWeight: FontWeight.bold,
                                  color: color,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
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
