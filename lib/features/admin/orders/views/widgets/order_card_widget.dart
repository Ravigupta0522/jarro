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
            status: OrderStatus.pending,
            count: counts.pending.toString(),
            icon: Icons.access_time_rounded,
            color: AppColors.purple,
            bgColor: AppColors.purple500.withOpacity(0.1),
          ),
          horizontalSpace10,
          OrderCard(
            title: OrderStatus.preparing.label,
            status: OrderStatus.preparing,
            count: counts.preparing.toString(),
            icon: Icons.restaurant_menu_rounded,
            color: AppColors.orange,
            bgColor: AppColors.amber50,
          ),
          horizontalSpace10,
          OrderCard(
            title: OrderStatus.ready.label,
            status: OrderStatus.ready,
            count: counts.ready.toString(),
            icon: Icons.dinner_dining_rounded,
            color: AppColors.dangerRed,
            bgColor: AppColors.dangerRed.withOpacity(0.1),
          ),
          horizontalSpace10,
          OrderCard(
            title: OrderStatus.delivered.label,
            status: OrderStatus.delivered,
            count: counts.delivered.toString(),
            icon: Icons.delivery_dining_rounded,
            color: AppColors.accentBlue,
            bgColor: AppColors.accentBlue.withOpacity(0.1),
          ),
          horizontalSpace10,
          OrderCard(
            title: OrderStatus.completed.label,
            status: OrderStatus.completed,
            count: counts.completed.toString(),
            icon: Icons.check_circle_rounded,
            color: AppColors.successGreen,
            bgColor: AppColors.successGreen.withOpacity(0.1),
          ),
          horizontalSpace10,
          OrderCard(
            title: OrderStatus.cancelled.label,
            status: OrderStatus.cancelled,
            count: counts.cancelled.toString(),
            icon: Icons.cancel_rounded,
            color: AppColors.red,
            bgColor: AppColors.red.withOpacity(0.1),
          ),
        ],
      ),
    ),
  );
}

class OrderCard extends StatelessWidget {
  final String title, count;
  final OrderStatus status;
  final IconData icon;
  final Color color;
  final Color bgColor;

  const OrderCard({
    super.key,
    required this.title,
    required this.status,
    required this.count,
    required this.icon,
    required this.color,
    required this.bgColor,
  });

  @override
  Widget build(BuildContext context) {
    final controller = Get.find<AdminOrderController>();

    return Obx(() {
      final isSelected = controller.selectedStatus.value == status;

      return HoverWidget(
        onTap: () {
          if (isSelected) {
            // Deselecting - reset to "All"
            controller.selectedStatus.value = null;
            controller.selectedStatusFilter.value = AppStrings.all.tr;
          } else {
            // Selecting - set to the status
            controller.selectedStatus.value = status;
            controller.selectedStatusFilter.value =
                status.stringValue.capitalizeFirstLetter();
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
              color: AppColors.white,
              borderRadius: BorderRadius.circular(10),
              border: Border.all(
                color: isSelected ? color.withOpacity(0.5) : AppColors.border,
                width: isSelected ? 1.5 : 1,
              ),
              boxShadow: [
                BoxShadow(
                  color: AppColors.black.withOpacity(isHovered ? 0.08 : 0.02),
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
                            color: AppColors.background,
                            borderRadius: BorderRadius.circular(6),
                          ),
                          child: Icon(icon,
                              color: AppColors.textSecondary, size: 18),
                        ),
                        horizontalSpace10,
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
                                style: f12SemiboldGrey.copyWith(
                                  color: AppColors.textSecondary,
                                ),
                              ),
                              verticalSpace2,
                              Text(
                                count,
                                style: f18BoldBlack.copyWith(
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
