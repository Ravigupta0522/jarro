import 'package:vfoods/features/jarro_user/user%20payment/controller/payment_controller.dart';
import 'package:vfoods/features/jarro_user/user%20payment/widgets/payment_counter_message.dart';
import 'package:vfoods/features/jarro_user/user%20payment/widgets/payment_instructions.dart';
import 'package:vfoods/features/jarro_user/user%20payment/widgets/payment_qr_code_card.dart';
import 'package:vfoods/features/jarro_user/user%20payment/widgets/payment_restaurant_logo.dart';
import 'package:vfoods/features/jarro_user/user%20payment/widgets/payment_restaurant_name.dart';
import 'package:vfoods/features/jarro_user/user%20payment/widgets/payment_share_button.dart';
import 'package:vfoods/features/jarro_user/user%20payment/widgets/payment_submit_button.dart';
import 'package:vfoods/features/jarro_user/user%20payment/widgets/payment_total_amount.dart';
import 'package:vfoods/features/jarro_user/user%20payment/widgets/shareable_qr_widget.dart';
import 'package:vfoods/core/helpers/exports.dart';

class UserPaymentScreen extends GetView<UserPaymentController> {
  const UserPaymentScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.white,
      appBar: AppBar(
        foregroundColor: AppColors.white,
        backgroundColor: AppColors.green,
        title: const Text(
          AppStrings.payment,
          style: TextStyle(
            color: AppColors.white,
            fontSize: 20,
            fontWeight: FontWeight.bold,
          ),
        ),
      ),
      body: Stack(
        children: [
          SafeArea(child: _buildBody()),
          // Hidden shareable QR widget for capture (positioned offscreen)
          Positioned(
            left: -10000,
            top: -10000,
            child: RepaintBoundary(
              key: controller.shareableQrKey,
              child: const ShareableQrWidget(),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildBody() {
    return Obx(() {
      final qrImage =
          controller.userOrderController.paymentSettings.value?.upiQrCodeUrl;
      final upiId = controller.userOrderController.paymentSettings.value?.upiId;

      final bool hasPaymentSettings = (qrImage != null && qrImage.isNotEmpty) ||
          (upiId != null && upiId.isNotEmpty);

      if (!hasPaymentSettings) {
        return PaymentCounterMessage(controller: controller);
      }

      return Stack(
        children: [
          // Main scrollable content
          SingleChildScrollView(
            child: Center(
              child: Padding(
                padding: const EdgeInsets.only(
                  left: 20,
                  right: 20,
                  top: 20,
                  bottom: 100,
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: [
                    PaymentRestaurantLogo(controller: controller),
                    verticalSpace5,
                    PaymentRestaurantName(controller: controller),
                    verticalSpace20,
                    PaymentTotalAmount(controller: controller),
                    verticalSpace5,
                    PaymentQrCodeCard(controller: controller),
                    verticalSpace20,
                    const PaymentInstructions(),
                    verticalSpace5,
                    const PaymentPoweredBy(),
                    verticalSpace20,
                  ],
                ),
              ),
            ),
          ),
          // Fixed submit button at bottom
          Positioned(
            left: 0,
            right: 0,
            bottom: 0,
            child: Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: AppColors.white,
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.05),
                    blurRadius: 10,
                    offset: const Offset(0, -2),
                  ),
                ],
              ),
              child: SafeArea(
                child: PaymentSubmitButton(controller: controller),
              ),
            ),
          ),
          // Share/Download button - top right
          Positioned(
            top: 16,
            right: 16,
            child: SafeArea(
              child: PaymentShareButton(controller: controller),
            ),
          ),
        ],
      );
    });
  }
}
