import 'package:vfoods/features/jarro_user/user%20payment/controller/payment_controller.dart';
import 'package:vfoods/features/jarro_user/user%20payment/widgets/payment_instructions.dart';
import 'package:vfoods/features/jarro_user/user%20payment/widgets/payment_restaurant_logo.dart';
import 'package:vfoods/features/jarro_user/user%20payment/widgets/payment_restaurant_name.dart';
import 'package:vfoods/features/jarro_user/user%20payment/widgets/payment_total_amount.dart';
import 'package:vfoods/core/helpers/exports.dart';

class PaymentCounterMessage extends StatelessWidget {
  final UserPaymentController controller;
  const PaymentCounterMessage({super.key, required this.controller});

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24.0),
        child: SingleChildScrollView(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              PaymentRestaurantLogo(controller: controller),
              verticalSpace20,
              PaymentRestaurantName(controller: controller),
              verticalSpace30,
              PaymentTotalAmount(controller: controller),
              verticalSpace20,
              Container(
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  color: AppColors.green.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(
                    color: AppColors.green.withOpacity(0.3),
                    width: 1,
                  ),
                ),
                child: Column(
                  children: [
                    const Icon(
                      Icons.payment_rounded,
                      size: 48,
                      color: AppColors.green,
                    ),
                    verticalSpace12,
                    const Text(
                      AppStrings.payAtCounterHindi,
                      style: f16BoldBlack,
                      textAlign: TextAlign.center,
                    ),
                    verticalSpace8,
                    const Text(
                      AppStrings.payAtCounter,
                      style: f12BoldGrey,
                      textAlign: TextAlign.center,
                    ),
                  ],
                ),
              ),
              verticalSpace20,
              const PaymentPoweredBy(),
            ],
          ),
        ),
      ),
    );
  }
}
