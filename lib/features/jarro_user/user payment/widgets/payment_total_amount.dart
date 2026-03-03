import 'package:vfoods/features/jarro_user/user%20payment/controller/payment_controller.dart';
import 'package:vfoods/core/helpers/exports.dart';

class PaymentTotalAmount extends StatelessWidget {
  final UserPaymentController controller;
  const PaymentTotalAmount({super.key, required this.controller});

  @override
  Widget build(BuildContext context) {
    return Obx(() => Container(
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
          decoration: BoxDecoration(
            color: AppColors.white,
            borderRadius: BorderRadius.circular(15),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(0.08),
                blurRadius: 10,
                offset: const Offset(0, 2),
              ),
            ],
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(Icons.receipt_long, color: AppColors.black, size: 20),
              horizontalSpace8,
              Text(
                "${AppStrings.totalAmount}: ₹${controller.totalAmount.value.toStringAsFixed(2)}",
                style: f16BoldBlack,
              ),
            ],
          ),
        ));
  }
}
