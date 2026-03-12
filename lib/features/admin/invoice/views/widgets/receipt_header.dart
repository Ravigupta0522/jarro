import 'package:vfoods/core/helpers/exports.dart';

class ReceiptHeader extends StatelessWidget {
  const ReceiptHeader({super.key});

  @override
  Widget build(BuildContext context) {
    final authController = Get.find<AuthController>();
    final restaurantName =
        authController.restaurant.value?.name?.capitalizeFirstLetter() ?? '';
    final restaurantAddress = authController.restaurant.value?.address ?? '';
    final restaurantPhone = authController.restaurant.value?.phone ?? '';
    final restaurantEmail =
        authController.user.value?.email?.capitalizeFirstLetter() ?? '';

    return Column(
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        // Logo Circle
        Container(
          width: 60,
          height: 60,
          decoration: const BoxDecoration(
            color: Colors.grey,
            shape: BoxShape.circle,
          ),
          child: Center(
            child: Text(
              restaurantName.isNotEmpty
                  ? restaurantName.substring(0, 1).toUpperCase()
                  : 'R',
              style: f32BoldWhite,
            ),
          ),
        ),
        verticalSpace8,

        // Restaurant Name (Centered)
        Text(
          restaurantName,
          textAlign: TextAlign.center,
          style: f16BoldBlack,
        ),
        verticalSpace4,

        // Restaurant Details
        if (restaurantAddress.isNotEmpty)
          Text(
            restaurantAddress.replaceAll('\n', ', '),
            style: f9RegularBlack,
            textAlign: TextAlign.center,
          ),
        if (restaurantPhone.isNotEmpty)
          Text(
            '${AppStrings.tel.tr}: $restaurantPhone',
            style: f9RegularBlack,
            textAlign: TextAlign.center,
          ),
        if (restaurantEmail.isNotEmpty)
          Text(
            '${AppStrings.email.tr}: $restaurantEmail',
            style: f9RegularBlack,
            textAlign: TextAlign.center,
          ),
        if (authController.paymentSettings.value?.gstNumber != null &&
            authController.paymentSettings.value!.gstNumber!.isNotEmpty)
          Text(
            '${AppStrings.gstNumber.tr}: ${authController.paymentSettings.value!.gstNumber}',
            style: f9RegularBlack,
            textAlign: TextAlign.center,
          ),
        verticalSpace8,
      ],
    );
  }
}
