import 'dart:html' as html; // 👈 IMPORTANT for Flutter Web

import 'package:vfoods/features/jarro_user/payment/widgets/upi_launcher_web.dart';

import '../../../core/helpers/exports.dart';
import '../../../core/models/response_model/user_order/socket_user_model.dart';
import 'widgets/payment_info_expansion_card.dart';
import 'widgets/qr_code_section_with_timer.dart';

class PaymentScreen extends StatelessWidget {
  const PaymentScreen({required this.order, super.key});
  final SocketUserOrderStatus order;

  @override
  Widget build(BuildContext context) {
    final double maxWidth = Helpers.isDesktop ? 1200 : double.infinity;

    return Scaffold(
      appBar: Helpers.isDesktop
          ? null
          : AppBar(
              title: appBarTitle(order),
              centerTitle: true,
              backgroundColor: AppColors.green,
              foregroundColor: AppColors.white,
            ),
      body: ConstrainedBox(
        constraints: BoxConstraints(maxWidth: maxWidth),
        child: SingleChildScrollView(
          child: Column(
            children: [
              header(),
              sectionTitle(AppStrings.quickPayOptions),
              const Padding(
                padding: EdgeInsets.symmetric(horizontal: 20),
                child: QrCodeSectionWithTimer(),
              ),
              verticalSpace10,
              upiSection(),
              verticalSpace20,
              secureFooter(),
            ],
          ),
        ),
      ),
    );
  }

  /// AppBar Title
  Widget appBarTitle(SocketUserOrderStatus order) {
    return Text(
      '${AppStrings.payForTable}${order.tableNumber}',
      style: f16RegularWhite,
    );
  }

  /// Header Section
  Widget header() {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 15, horizontal: 15),
      color: AppColors.green,
      width: double.infinity,
      child: Column(
        children: [
          if (Helpers.isDesktop) appBarTitle(order),
          if (Helpers.isDesktop) verticalSpace8,
          amountText(),
          verticalSpace8,
          billButton(),
        ],
      ),
    );
  }

  /// Amount Text
  Widget amountText() {
    return Text(
      '₹${(order.amount?.toDouble() ?? 0.0).toStringAsFixed(2)}',
      style: f14BoldWhite.copyWith(fontSize: 40),
    );
  }

  /// Bill Details Button
  Widget billButton() {
    return TextButton(
      onPressed: () {
        Get.dialog(
          AlertDialog(
            title: const Text(AppStrings.billDetails),
            content: SingleChildScrollView(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('${AppStrings.orderId}${order.orderId ?? "-"}',
                      style: f16RegularBlack),
                  Text('${AppStrings.table}${order.tableNumber ?? "-"}',
                      style: f16RegularBlack),
                  const Divider(),
                  const Text(AppStrings.charges, style: f14BoldBlack),
                  Text(
                      '${AppStrings.subtotal}${order.amount?.toDouble() ?? 0.0}',
                      style: f14RegularBlack),
                  const Text(AppStrings.gst, style: f14RegularBlack),
                  const Text(AppStrings.serviceCharge, style: f14RegularBlack),
                  const Divider(),
                  Text(
                      '${AppStrings.grandTotal}${order.amount?.toDouble() ?? 0.0}',
                      style: f16BoldBlack),
                  const SizedBox(height: 12),
                  Row(
                    children: [
                      const Text(AppStrings.paymentStatus, style: f14BoldBlack),
                      Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 8, vertical: 4),
                        decoration: BoxDecoration(
                          color: Colors.red[100],
                          borderRadius: BorderRadius.circular(6),
                        ),
                        child: const Text(
                          AppStrings.unpaid,
                          style: TextStyle(
                            color: Colors.red,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            actions: [
              TextButton(
                onPressed: () => Get.back(),
                child: const Text(AppStrings.close),
              ),
            ],
          ),
        );
      },
      child: const Text(
        AppStrings.tapToViewBill,
        style: TextStyle(
          color: AppColors.white54,
          fontSize: 14,
          decoration: TextDecoration.underline,
          decorationColor: AppColors.white54,
        ),
      ),
    );
  }

  /// Section Title
  Widget sectionTitle(String title) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 20, 20, 10),
      child: Text(title, style: f18BoldBlack),
    );
  }

  /// ========= UPI SECTION WITH PAY BUTTON ========= ///
  Widget upiSection() {
    final double amount = order.amount?.toDouble() ?? 0.0;

    return PaymentInfoExpansionCard(
      icon: Icons.payments,
      title: AppStrings.payByUpiId,
      titleStyle: f14BoldBlack60,
      children: [
        copyRow('atin8874@okaxis'),
        verticalSpace5,
        copyRow('atin8874@oksbi'),
        verticalSpace5,
        copyRow('atin8874@okhdfc'),
        verticalSpace10,

        // PAY NOW BUTTON
        SizedBox(
          width: double.infinity,
          child: ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.green,
              foregroundColor: AppColors.white,
              padding: const EdgeInsets.symmetric(vertical: 14),
            ),
            onPressed: () => openUpiApp(amount),
            child: const Text(
              "Pay Now with UPI App",
              style: f16RegularWhite,
            ),
          ),
        ),
      ],
    );
  }

  Widget copyRow(String value) {
    return Row(
      children: [
        Expanded(
          child: Align(
            alignment: Alignment.centerLeft,
            child: Text(value, style: f16RegularBlack),
          ),
        ),
        IconButton(
          icon: const Icon(Icons.copy, size: 18),
          tooltip: 'Copy',
          onPressed: () {
            Get.snackbar('Copied', value, snackPosition: SnackPosition.BOTTOM);
            Helpers.copyToClipboard(value);
          },
        ),
      ],
    );
  }

  /// Secure Footer
  Widget secureFooter() {
    return Center(
      child: Padding(
        padding: const EdgeInsets.only(bottom: 10),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(Icons.lock, size: 16, color: AppColors.grey),
            horizontalSpace5,
            const Text(
              AppStrings.secureFooter,
              style: f12RegularGrey,
            ),
          ],
        ),
      ),
    );
  }
}
