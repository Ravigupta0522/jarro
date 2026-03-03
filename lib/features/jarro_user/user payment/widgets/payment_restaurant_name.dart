import 'package:vfoods/features/jarro_user/user%20payment/controller/payment_controller.dart';
import 'package:vfoods/core/helpers/exports.dart';

class PaymentRestaurantName extends StatelessWidget {
  final UserPaymentController controller;
  const PaymentRestaurantName({super.key, required this.controller});

  @override
  Widget build(BuildContext context) {
    final restaurant =
        controller.userOrderController.qrInfoResponse.value?.table?.restaurant;
    return Text(
      restaurant?.name ?? AppStrings.defaultRestaurantName,
      style: f16BoldBlack,
      textAlign: TextAlign.center,
    );
  }
}
