import 'package:vfoods/core/helpers/exports.dart';
import 'package:vfoods/features/admin/orders/controller/admin_order_controller.dart';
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
      padding: EdgeInsets.symmetric(
        horizontal: 12,
        vertical: Helpers.isMobile ? 12 : 24,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _headerCard(),
          verticalSpace12,
          content(controller),
        ],
      ),
    );
  }

  // ===================== HEADER =====================
  Widget _headerCard() {
    final order = controller.selectedOrder.value;
    final authController = Get.find<AuthController>();
    final gstNumber = authController.paymentSettings.value?.gstNumber;
    final showGst = gstNumber != null && gstNumber.isNotEmpty;

    return card(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Order ID + Date
          Helpers.isMobile
              ? Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    RichText(
                      text: TextSpan(
                        children: [
                          TextSpan(
                              text: AppStrings.orderHash.tr, style: f18BoldBlack),
                          TextSpan(
                            text: order?.orderNumber ?? '',
                            style:
                                f18BoldBlack.copyWith(color: AppColors.black54),
                          ),
                        ],
                      ),
                    ),
                    verticalSpace8,
                    Text(
                      Helpers.format(
                        order?.timeStamp?.orderedAt,
                        pattern: "dd MMM yyyy · hh:mm a",
                      ),
                      style: f14RegularGrey,
                    ),
                  ],
                )
              : Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Flexible(
                      child: RichText(
                        text: TextSpan(
                          children: [
                            TextSpan(
                                text: AppStrings.orderHash.tr,
                                style: f18BoldBlack),
                            TextSpan(
                              text: order?.orderNumber ?? '',
                              style: f18BoldBlack.copyWith(
                                  color: AppColors.black54),
                            ),
                          ],
                        ),
                      ),
                    ),
                    horizontalSpace12,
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
                    Expanded(child: _tableCard()),
                    horizontalSpace12,
                    Expanded(child: _paymentCard()),
                    if (showGst) ...[
                      horizontalSpace12,
                      Expanded(child: _gstCard(gstNumber)),
                    ],
                  ],
                )
              : Column(
                  children: [
                    Row(
                      children: [
                        Expanded(child: _statusCard()),
                        horizontalSpace10,
                        Expanded(child: _tableCard()),
                      ],
                    ),
                    verticalSpace10,
                    Row(
                      children: [
                        Expanded(child: _paymentCard()),
                        horizontalSpace10,
                        Expanded(
                            child: showGst
                                ? _gstCard(gstNumber)
                                : _customerCard()),
                      ],
                    ),
                    if (showGst) ...[
                      verticalSpace10,
                      _customerCard(),
                    ],
                  ],
                ),
        ],
      ),
    );
  }

  // ===================== STATUS =====================
  Widget _statusCard() {
    final statusRaw = controller.selectedOrder.value?.status?.toString() ?? '';
    final status = statusRaw.contains('.')
        ? statusRaw.split('.').last.toLowerCase()
        : statusRaw.toLowerCase();
    final isCompleted = status == 'completed';

    String getStatusDisplay(String s) {
      if (s.isEmpty) return AppStrings.unknown.tr;
      return s[0].toUpperCase() + s.substring(1);
    }

    return Container(
      padding: EdgeInsets.all(Helpers.isMobile ? 8 : 12),
      decoration: BoxDecoration(
        color:
            isCompleted ? AppColors.green.withOpacity(0.1) : AppColors.grey100,
        borderRadius: BorderRadius.circular(10),
      ),
      child: Row(
        children: [
          CircleAvatar(
            radius: Helpers.isMobile ? 14 : 14,
            backgroundColor: isCompleted ? AppColors.green : AppColors.grey400,
            child: Icon(Icons.check,
                color: AppColors.white, size: Helpers.isMobile ? 16 : 16),
          ),
          SizedBox(width: Helpers.isMobile ? 8 : 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(AppStrings.orderStatusHeader.tr,
                    style: Helpers.isMobile ? f10RegularGrey : f12BoldGrey),
                verticalSpace4,
                Text(
                  getStatusDisplay(status),
                  style:
                      (Helpers.isMobile ? f12BoldBlack : f14BoldBlack).copyWith(
                    color: isCompleted ? AppColors.green : AppColors.black,
                  ),
                  overflow: TextOverflow.ellipsis,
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
      title: user?.name?.capitalizeFirstLetter() ?? AppStrings.na.tr,
      subtitle: user?.mobile ?? AppStrings.na.tr,
    );
  }

  // ===================== TABLE =====================
  Widget _tableCard() {
    final table = controller.selectedOrder.value?.tableId;
    final tableNumber = table?.tableNumber ?? AppStrings.na.tr;
    final location = table?.location ?? AppStrings.noLocation.tr;

    return infoCard(
      icon: Icons.table_restaurant,
      title: '${AppStrings.table.tr} $tableNumber',
      subtitle: location,
    );
  }

  // ===================== PAYMENT =====================
  Widget _paymentCard() {
    final invoice = controller.selectedOrderInvoice.value;
    final order = controller.selectedOrder.value;
    Get.find<AuthController>();

    final dynamic charges = invoice?.charges ?? order?.charges;
    final dynamic payment = invoice?.payment ?? order?.payment;

    final paymentStatus = payment?.status?.toString() ?? '';
    final isPaid = paymentStatus.toLowerCase() == 'paid';

    return Container(
      padding: EdgeInsets.all(Helpers.isMobile ? 8 : 12),
      decoration: BoxDecoration(
        color: AppColors.grey100,
        borderRadius: BorderRadius.circular(10),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(AppStrings.paymentDetails.tr,
                    style: Helpers.isMobile ? f10RegularGrey : f12BoldGrey),
                verticalSpace4,
                Text(
                  "${AppStrings.rupeeSymbol.tr} ${charges?.grandTotal ?? 0}",
                  style: Helpers.isMobile ? f14BoldBlack : f18BoldBlack,
                  overflow: TextOverflow.ellipsis,
                ),
              ],
            ),
          ),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
            decoration: BoxDecoration(
              color: isPaid ? AppColors.green : AppColors.orange,
              borderRadius: BorderRadius.circular(4),
            ),
            child: Text(
              isPaid ? AppStrings.paid.tr : AppStrings.pending.tr,
              style:
                  f12BoldWhite.copyWith(fontSize: Helpers.isMobile ? 10 : 12),
            ),
          ),
        ],
      ),
    );
  }

  // ===================== GST CARD =====================
  Widget _gstCard(String gstNumber) {
    return Container(
      width: double.infinity,
      padding: EdgeInsets.all(Helpers.isMobile ? 8 : 12),
      decoration: BoxDecoration(
        color: AppColors.grey100,
        borderRadius: BorderRadius.circular(10),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(AppStrings.gstNumber.tr,
              style: Helpers.isMobile ? f10RegularGrey : f12BoldGrey),
          verticalSpace4,
          Text(
            gstNumber,
            style: Helpers.isMobile
                ? f12BoldBlack
                : f18BoldBlack.copyWith(fontSize: 14),
            overflow: TextOverflow.ellipsis,
          ),
        ],
      ),
    );
  }
}
