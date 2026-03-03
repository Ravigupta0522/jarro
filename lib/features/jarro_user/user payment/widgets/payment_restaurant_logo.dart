import 'package:vfoods/features/jarro_user/user%20payment/controller/payment_controller.dart';
import 'package:vfoods/core/helpers/exports.dart';

class PaymentRestaurantLogo extends StatelessWidget {
  final UserPaymentController controller;
  const PaymentRestaurantLogo({super.key, required this.controller});

  @override
  Widget build(BuildContext context) {
    return Obx(() {
      final restaurant = controller
          .userOrderController.qrInfoResponse.value?.table?.restaurant;
      var logoUrl = restaurant?.logoUrl;

      if (logoUrl != null &&
          logoUrl.isNotEmpty &&
          !logoUrl.startsWith('http')) {
        logoUrl = '${AppConstants.baseUrl}/$logoUrl';
      }

      return Container(
        width: 80,
        height: 80,
        decoration: BoxDecoration(
          color: AppColors.white,
          shape: BoxShape.circle,
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.1),
              blurRadius: 10,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: ClipOval(
          child: logoUrl != null && logoUrl.isNotEmpty
              ? Image.network(
                  logoUrl,
                  fit: BoxFit.cover,
                  loadingBuilder: (context, child, loadingProgress) {
                    if (loadingProgress == null) return child;
                    return Center(
                      child: CircularProgressIndicator(
                        value: loadingProgress.expectedTotalBytes != null
                            ? loadingProgress.cumulativeBytesLoaded /
                                loadingProgress.expectedTotalBytes!
                            : null,
                        strokeWidth: 2,
                      ),
                    );
                  },
                  errorBuilder: (_, __, ___) => const Icon(
                    Icons.restaurant_menu,
                    size: 40,
                    color: AppColors.primary,
                  ),
                )
              : const Icon(
                  Icons.restaurant_menu,
                  size: 40,
                  color: AppColors.primary,
                ),
        ),
      );
    });
  }
}
