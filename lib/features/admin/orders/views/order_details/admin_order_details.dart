import 'package:vfoods/core/helpers/exports.dart';
import 'package:vfoods/features/admin/orders/admin_order_controller.dart';
import 'package:vfoods/features/admin/orders/views/order_details/widget/card_header_widgets.dart';
import 'package:vfoods/features/admin/orders/views/order_details/widget/order_details_footer.dart';
import 'package:vfoods/features/admin/orders/views/order_details/widget/order_responsive_widget.dart';

class AdminOrderDetailsWidget extends GetView<AdminOrderController> {
  const AdminOrderDetailsWidget({super.key});

  @override
  Widget build(BuildContext context) {
    return Obx(() {
      return AppScaffold(
        backgroundColor: AppColors.white,
        body: Column(
          children: [
            if (Helpers.isDesktop) const AdminHeaderWidget(),
            Expanded(child: _body()),
            footer(controller),
          ],
        ),
      );
    });
  }

  // ===================== BODY =====================
  Widget _body() {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _headerCard(),
          verticalSpace16,
          content(controller),
        ],
      ),
    );
  }

  // ===================== HEADER =====================
  Widget _headerCard() {
    final order = controller.selectedOrder.value;

    return card(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Order ID + Date
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              RichText(
                text: TextSpan(
                  children: [
                    const TextSpan(text: 'Order #', style: f18BoldBlack),
                    TextSpan(
                      text: order?.orderNumber ?? '',
                      style: f18BoldBlack.copyWith(color: AppColors.black54),
                    ),
                  ],
                ),
              ),
              Text(
                Helpers.format(
                  order?.timeStamp?.orderedAt,
                  pattern: "dd MMM yyyy · hh:mm a",
                ),
                style: f14RegularGrey,
              ),
            ],
          ),

          verticalSpace16,

          Helpers.isDesktop
              ? Row(
                  children: [
                    Expanded(child: _statusCard()),
                    horizontalSpace12,
                    Expanded(child: _customerCard()),
                    horizontalSpace12,
                    Expanded(child: _paymentCard()),
                  ],
                )
              : Column(
                  children: [
                    _statusCard(),
                    verticalSpace10,
                    _customerCard(),
                    verticalSpace10,
                    _paymentCard(),
                  ],
                ),
        ],
      ),
    );
  }

  // ===================== STATUS =====================
  Widget _statusCard() {
    final statusRaw = controller.selectedOrder.value?.status?.toString() ?? '';
    // Extract actual status from enum (e.g., "OrderStatus.preparing" -> "preparing")
    final status = statusRaw.contains('.')
        ? statusRaw.split('.').last.toLowerCase()
        : statusRaw.toLowerCase();
    final isCompleted = status == 'completed';

    // Format status for display
    String getStatusDisplay(String s) {
      if (s.isEmpty) return 'Unknown';
      return s[0].toUpperCase() + s.substring(1);
    }

    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color:
            isCompleted ? AppColors.green.withOpacity(0.1) : AppColors.grey100,
        borderRadius: BorderRadius.circular(10),
      ),
      child: Row(
        children: [
          CircleAvatar(
            radius: 14,
            backgroundColor: isCompleted ? AppColors.green : AppColors.grey400,
            child: const Icon(Icons.check, color: AppColors.white, size: 16),
          ),
          horizontalSpace10,
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text('Order Status', style: f12RegularGrey),
                verticalSpace4,
                Text(
                  getStatusDisplay(status),
                  style: f14BoldBlack.copyWith(
                    color: isCompleted ? AppColors.green : AppColors.black,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  // ===================== CUSTOMER =====================
  Widget _customerCard() {
    final user = controller.selectedOrder.value?.user;

    return infoCard(
      icon: Icons.person,
      title: user?.name?.capitalizeFirstLetter() ?? 'N/A',
      subtitle: user?.mobile ?? 'N/A',
    );
  }

  // ===================== PAYMENT =====================
  Widget _paymentCard() {
    final charges = controller.selectedOrder.value?.charges;
    final paymentStatus =
        controller.selectedOrder.value?.payment?.status?.toString() ?? '';
    final isPaid = paymentStatus.toLowerCase() == 'paid';

    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: AppColors.grey100,
        borderRadius: BorderRadius.circular(10),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text('Payment Details', style: f12RegularGrey),
          verticalSpace4,
          Text("₹ ${charges?.grandTotal ?? 0}", style: f18BoldBlack),
          verticalSpace4,
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
            decoration: BoxDecoration(
              color: isPaid ? AppColors.green : AppColors.orange,
              borderRadius: BorderRadius.circular(4),
            ),
            child: Text(
              isPaid ? 'Paid' : 'Pending',
              style: f12BoldWhite,
            ),
          ),
        ],
      ),
    );
  }

  // ===================== CHARGES =====================

  // ===================== FOOTER =====================
}
