import 'package:vfoods/features/admin/orders/controller/admin_order_controller.dart';
import 'package:vfoods/features/admin/orders/views/order_details/widget/order_details_action.dart';

import '../../../../../../core/helpers/exports.dart';

Widget footer(AdminOrderController controller) {
  return Obx(() {
    final order = controller.selectedOrder.value;
    final isCancelled =
        order?.status?.toString().toLowerCase().contains('cancelled') ?? false;

    if (isCancelled) return const SizedBox.shrink();

    return Container(
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: Colors.white,
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.06),
            blurRadius: 12,
            offset: const Offset(0, -2),
          ),
        ],
      ),
      child: invoiceActionButtons(controller),
    );
  });
}
