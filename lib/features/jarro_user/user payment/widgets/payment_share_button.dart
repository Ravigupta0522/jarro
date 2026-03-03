import 'package:vfoods/features/jarro_user/user%20payment/controller/payment_controller.dart';
import 'package:vfoods/core/helpers/exports.dart';

class PaymentShareButton extends StatelessWidget {
  final UserPaymentController controller;
  const PaymentShareButton({super.key, required this.controller});

  @override
  Widget build(BuildContext context) {
    final bool isDesktop = GetPlatform.isDesktop;

    return Obx(() {
      if (controller.isProcessing.value) {
        return Container(
          padding: const EdgeInsets.all(12),
          decoration: const BoxDecoration(
            color: AppColors.white,
            shape: BoxShape.circle,
          ),
          child: const SizedBox(
            height: 24,
            width: 24,
            child: CircularProgressIndicator(
              strokeWidth: 2,
              valueColor: AlwaysStoppedAnimation<Color>(AppColors.primary),
            ),
          ),
        );
      }

      return Material(
        color: AppColors.white,
        shape: const CircleBorder(),
        elevation: 4,
        child: InkWell(
          customBorder: const CircleBorder(),
          onTap: isDesktop ? controller.downloadQr : controller.shareQr,
          child: Padding(
            padding: const EdgeInsets.all(12),
            child: Icon(
              isDesktop ? Icons.download_rounded : Icons.share_rounded,
              size: 24,
              color: AppColors.black,
            ),
          ),
        ),
      );
    });
  }
}
