import 'package:vfoods/core/helpers/exports.dart';

class PaymentInstructions extends StatelessWidget {
  const PaymentInstructions({super.key});

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        const Text(
          AppStrings.scanQrToPay,
          style: TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.w600,
            color: AppColors.black,
          ),
          textAlign: TextAlign.center,
        ),
        verticalSpace12,
        const Text(AppStrings.useAnyUpiApp, style: f14RegularBlack),
      ],
    );
  }
}

class PaymentPoweredBy extends StatelessWidget {
  const PaymentPoweredBy({super.key});

  @override
  Widget build(BuildContext context) {
    return const Text(
      AppStrings.poweredByJarro,
      style: TextStyle(fontSize: 12, color: AppColors.grey),
    );
  }
}
