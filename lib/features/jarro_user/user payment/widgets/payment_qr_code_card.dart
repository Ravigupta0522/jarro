import 'package:vfoods/features/jarro_user/user%20payment/controller/payment_controller.dart';
import 'package:vfoods/core/helpers/exports.dart';

class PaymentQrCodeCard extends StatelessWidget {
  final UserPaymentController controller;
  const PaymentQrCodeCard({super.key, required this.controller});

  @override
  Widget build(BuildContext context) {
    final qrImage =
        controller.userOrderController.paymentSettings.value?.upiQrCodeUrl;
    final upiId = controller.userOrderController.paymentSettings.value?.upiId;

    return RepaintBoundary(
      key: controller.qrKey,
      child: Container(
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          color: AppColors.white,
          borderRadius: BorderRadius.circular(20),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.1),
              blurRadius: 20,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            qrImage != null
                ? ClipRRect(
                    borderRadius: BorderRadius.circular(12),
                    child: Image.network(
                      qrImage,
                      width: 260,
                      height: 260,
                      fit: BoxFit.cover,
                    ),
                  )
                : const SizedBox(
                    width: 260,
                    height: 260,
                    child: Center(child: CircularProgressIndicator()),
                  ),
            verticalSpace12,
            if (upiId != null && upiId.isNotEmpty)
              Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Icon(Icons.account_balance_wallet,
                      color: AppColors.primary, size: 16),
                  horizontalSpace5,
                  Text(upiId, style: f18BoldBlack),
                ],
              ),
          ],
        ),
      ),
    );
  }
}
