import '../../../../../../core/helpers/exports.dart';
import '../../../admin_order_controller.dart';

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
                const Text(AppStrings.orderProgress, style: f16BoldPrimary),
                if (hasInvoice) ...[
                  const SizedBox(width: 8),
                  const Icon(Icons.lock, color: Colors.orange, size: 16),
                  const SizedBox(width: 4),
                  Text(
                    '(Locked)',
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
              opacity: hasInvoice ? 0.6 : 1.0,
              child: Row(
                children: List.generate(steps.length, (index) {
                  final isLast = index == steps.length - 1;
                  final isActive = index <= currentIndex;
                  final step = steps[index];

                  return Expanded(
                    child: Row(
                      children: [
                        // Step circle
                        Expanded(
                          child: GestureDetector(
                            onTap: () async {
                              // Prevent updates if order is locked (invoice exists or already completed)
                              if (hasInvoice ||
                                  currentStatus == OrderStatus.completed) {
                                return;
                              }

                              await controller.updateOrderStatus(
                                controller.selectedOrder.value?.id ?? "",
                                step,
                              );
                            },
                            child: MouseRegion(
                              cursor: (hasInvoice ||
                                      currentStatus == OrderStatus.completed ||
                                      step == OrderStatus.completed)
                                  ? SystemMouseCursors.forbidden
                                  : SystemMouseCursors.click,
                              child: Column(
                                children: [
                                  // Circle
                                  Container(
                                    width: 40,
                                    height: 40,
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
                                      size: 20,
                                    ),
                                  ),
                                  const SizedBox(height: 8),
                                  // Label
                                  Text(
                                    step.label,
                                    style: TextStyle(
                                      fontSize: 12,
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
                        if (!isLast)
                          Expanded(
                            child: Container(
                              height: 2,
                              margin: const EdgeInsets.only(bottom: 30),
                              color: isActive
                                  ? AppColors.primary
                                  : Colors.grey.shade300,
                            ),
                          ),
                      ],
                    ),
                  );
                }),
              ),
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
