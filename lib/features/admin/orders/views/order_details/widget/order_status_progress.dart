import '../../../../../../core/helpers/exports.dart';
import '../../../controller/admin_order_controller.dart';

class OrderStatusProgress extends StatelessWidget {
  final AdminOrderController controller = Get.find<AdminOrderController>();

  OrderStatusProgress({super.key});

  @override
  Widget build(BuildContext context) {
    return Obx(() {
      final currentStatus =
          controller.selectedOrder.value?.status ?? OrderStatus.pending;

      final steps = [
        OrderStatus.pending,
        OrderStatus.preparing,
        OrderStatus.ready,
        OrderStatus.delivered,
      ];

      // Only show completed step if the order is actually completed
      if (currentStatus == OrderStatus.completed) {
        steps.add(OrderStatus.completed);
      }

      final currentIndex = steps.indexOf(currentStatus);
      final hasInvoice =
          controller.selectedOrder.value?.invoiceId?.isNotEmpty ?? false;

      final isLocked = currentStatus == OrderStatus.completed && hasInvoice;

      return Container(
        width: double.infinity,
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: Colors.grey.shade200),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.05),
              blurRadius: 10,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                const Icon(Icons.timeline, color: AppColors.primary, size: 20),
                const SizedBox(width: 8),
                Text(AppStrings.orderProgress.tr, style: f16BoldPrimary),
                if (isLocked) ...[
                  const SizedBox(width: 8),
                  const Icon(Icons.lock, color: Colors.orange, size: 16),
                  const SizedBox(width: 4),
                  Text(
                    AppStrings.locked.tr,
                    style: TextStyle(
                      fontSize: 12,
                      color: Colors.orange.shade700,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ],
              ],
            ),
            const SizedBox(height: 20),
            // Progress bar
            Opacity(
              opacity: isLocked ? 0.6 : 1.0,
              child: Builder(builder: (context) {
                final stepWidgets = List.generate(steps.length, (index) {
                  final isLast = index == steps.length - 1;
                  final isActive = index <= currentIndex;
                  final step = steps[index];

                  Widget lineWidget;
                  if (!isLast) {
                    if (Helpers.isMobile) {
                      lineWidget = Container(
                        height: 2,
                        width: 10,
                        margin: const EdgeInsets.only(bottom: 24),
                        color:
                            isActive ? AppColors.primary : Colors.grey.shade300,
                      );
                    } else {
                      lineWidget = Expanded(
                        child: Container(
                          height: 2,
                          margin: const EdgeInsets.only(bottom: 24),
                          color: isActive
                              ? AppColors.primary
                              : Colors.grey.shade300,
                        ),
                      );
                    }
                  } else {
                    lineWidget = const SizedBox.shrink();
                  }

                  Widget stepItem = Row(
                    children: [
                      // Step circle
                      Expanded(
                        child: GestureDetector(
                          onTap: () async {
                            // Prevent updates if order is locked (completed with invoice)
                            if (isLocked) {
                              return;
                            }

                            await controller.updateOrderStatus(
                              controller.selectedOrder.value?.id ?? "",
                              step,
                            );
                          },
                          child: MouseRegion(
                            cursor: (isLocked || step == OrderStatus.completed)
                                ? SystemMouseCursors.forbidden
                                : SystemMouseCursors.click,
                            child: Column(
                              children: [
                                // Circle
                                Container(
                                  width: 32,
                                  height: 32,
                                  decoration: BoxDecoration(
                                    shape: BoxShape.circle,
                                    color: isActive
                                        ? AppColors.primary
                                        : Colors.grey.shade200,
                                    border: Border.all(
                                      color: isActive
                                          ? AppColors.primary
                                          : Colors.grey.shade300,
                                      width: 2,
                                    ),
                                  ),
                                  child: Icon(
                                    index < currentIndex
                                        ? Icons.check
                                        : _getStepIcon(step),
                                    color: isActive
                                        ? Colors.white
                                        : Colors.grey.shade400,
                                    size: 16,
                                  ),
                                ),
                                const SizedBox(height: 8),
                                // Label
                                Text(
                                  step.label,
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: TextStyle(
                                    fontSize: Helpers.isMobile ? 9 : 11,
                                    fontWeight: isActive
                                        ? FontWeight.w600
                                        : FontWeight.w400,
                                    color: isActive
                                        ? AppColors.primary
                                        : Colors.grey.shade600,
                                  ),
                                  textAlign: TextAlign.center,
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                      // Connecting line
                      if (!isLast) lineWidget,
                    ],
                  );

                  return Expanded(child: stepItem);
                });

                return Row(children: stepWidgets);
              }),
            ),
          ],
        ),
      );
    });
  }

  IconData _getStepIcon(OrderStatus status) {
    switch (status) {
      case OrderStatus.pending:
        return Icons.schedule;
      case OrderStatus.preparing:
        return Icons.restaurant;
      case OrderStatus.ready:
        return Icons.done_all;
      case OrderStatus.delivered:
        return Icons.table_bar;
      case OrderStatus.completed:
        return Icons.verified_user;
      default:
        return Icons.circle;
    }
  }
}
