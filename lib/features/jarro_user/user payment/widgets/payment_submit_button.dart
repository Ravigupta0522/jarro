import 'package:vfoods/features/jarro_user/user%20payment/controller/payment_controller.dart';
import 'package:vfoods/features/jarro_user/user%20payment/widgets/payment_submission_form.dart';
import 'package:vfoods/core/helpers/exports.dart';

class PaymentSubmitButton extends StatelessWidget {
  final UserPaymentController controller;
  const PaymentSubmitButton({super.key, required this.controller});

  void _showBottomSheet() {
    Get.bottomSheet(
      const PaymentSubmissionBottomSheet(),
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      isDismissible: true,
      enableDrag: true,
    );
  }

  @override
  Widget build(BuildContext context) {
    return Obx(() {
      final status = controller.paymentVerificationStatus.value;

      if (status == 'verified') {
        return Container(
          width: double.infinity,
          padding: const EdgeInsets.symmetric(vertical: 16),
          decoration: BoxDecoration(
            color: AppColors.green.withOpacity(0.1),
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: AppColors.green),
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Icon(Icons.check_circle_rounded, color: AppColors.green),
              horizontalSpace8,
              const Text(
                AppStrings.paymentVerifiedOrderCompleted,
                style: TextStyle(
                  color: AppColors.green,
                  fontWeight: FontWeight.bold,
                  fontSize: 16,
                ),
              ),
            ],
          ),
        );
      }

      if (status == 'pending') {
        return Container(
          width: double.infinity,
          padding: const EdgeInsets.symmetric(vertical: 16),
          decoration: BoxDecoration(
            color: AppColors.orange.withOpacity(0.1),
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: AppColors.orange),
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const SizedBox(
                height: 20,
                width: 20,
                child: CircularProgressIndicator(
                  strokeWidth: 2,
                  valueColor: AlwaysStoppedAnimation<Color>(AppColors.orange),
                ),
              ),
              horizontalSpace12,
              const Text(
                AppStrings.verificationPending,
                style: TextStyle(
                  color: AppColors.orange,
                  fontWeight: FontWeight.bold,
                  fontSize: 16,
                ),
              ),
            ],
          ),
        );
      }

      return PrimaryButton(
        onPressed: _showBottomSheet,
        text: AppStrings.submitPaymentProof,
      );
    });
  }
}
