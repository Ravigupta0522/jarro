import 'package:vfoods/features/jarro_user/user%20payment/controller/payment_controller.dart';
import '../../../../core/helpers/exports.dart';

/// Shareable QR widget - used for capture and share
/// This widget has blue gradient background like table QR
class ShareableQrWidget extends GetView<UserPaymentController> {
  const ShareableQrWidget({super.key});

  @override
  Widget build(BuildContext context) {
    final restaurant =
        controller.userOrderController.qrInfoResponse.value?.table?.restaurant;
    final qrImage =
        controller.userOrderController.paymentSettings.value?.upiQrCodeUrl;

    return Container(
      width: 450,
      padding: const EdgeInsets.symmetric(vertical: 40, horizontal: 30),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [
            Color(0xFF1B237D),
            Color(0xFF4A4E91),
            Color(0xFF9EA1D4),
          ],
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
        ),
        borderRadius: BorderRadius.circular(24),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          // Restaurant Logo
          _buildLogo(restaurant?.logoUrl),
          verticalSpace10,

          // Restaurant Name
          Text(
            restaurant?.name ?? AppStrings.defaultRestaurantName.tr,
            style: const TextStyle(
              fontSize: 26,
              fontWeight: FontWeight.w600,
              color: AppColors.white,
              letterSpacing: 0.5,
            ),
          ),
          verticalSpace10,

          // Total Amount Badge
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 10),
            decoration: BoxDecoration(
              gradient: const LinearGradient(
                colors: [
                  Color(0xFF3498DB),
                  Color(0xFFE74C3C),
                ],
              ),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Icon(
                  Icons.receipt_long,
                  color: Colors.white,
                  size: 22,
                ),
                const SizedBox(width: 8),
                Obx(() => Text(
                      "${AppStrings.total.tr}: ${AppStrings.rupeeSymbol.tr}${controller.totalAmount.value.toStringAsFixed(2)}",
                      style: const TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                        color: AppColors.white,
                      ),
                    )),
              ],
            ),
          ),
          verticalSpace20,

          // QR Code
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: AppColors.white,
              borderRadius: BorderRadius.circular(20),
              boxShadow: [
                BoxShadow(
                  color: AppColors.black.withOpacity(0.12),
                  blurRadius: 20,
                  offset: const Offset(0, 10),
                ),
              ],
            ),
            child: qrImage != null
                ? ClipRRect(
                    borderRadius: BorderRadius.circular(12),
                    child: Image.network(
                      qrImage,
                      width: 280,
                      height: 280,
                      fit: BoxFit.cover,
                    ),
                  )
                : const SizedBox(
                    width: 280,
                    height: 280,
                    child: Center(child: CircularProgressIndicator()),
                  ),
          ),
          verticalSpace20,

          // UPI Icons
          _buildUpiIcons(),
          verticalSpace12,

          // UPI ID
          _buildUpiId(),
          verticalSpace20,

          // Footer Text
          Text(
            AppStrings.scanAndPaySecurely.tr,
            style: const TextStyle(
              fontSize: 22,
              fontWeight: FontWeight.bold,
              color: AppColors.white,
            ),
          ),
          verticalSpace5,
          Text(
            "${AppStrings.scanQrToPay.tr}\n${AppStrings.useAnyUpiApp.tr}",
            textAlign: TextAlign.center,
            style: const TextStyle(
              fontSize: 16,
              color: AppColors.white,
            ),
          ),
          verticalSpace20,
          Text(
            AppStrings.jarroMessage.tr,
            style: const TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.bold,
              color: AppColors.white,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildLogo(String? url) {
    // Add base URL if logo URL is relative
    if (url != null && url.isNotEmpty && !url.startsWith('http')) {
      url = '${AppConstants.baseUrl}/$url';
    }

    return Container(
      width: 90,
      height: 90,
      decoration: BoxDecoration(
        color: AppColors.white,
        shape: BoxShape.circle,
        border: Border.all(color: Colors.amber, width: 2),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.2),
            blurRadius: 10,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      child: ClipOval(
        child: url != null && url.isNotEmpty
            ? Image.network(
                url,
                fit: BoxFit.cover,
                errorBuilder: (_, __, ___) => const Icon(
                  Icons.restaurant_menu,
                  size: 40,
                  color: Colors.orange,
                ),
              )
            : const Icon(
                Icons.restaurant_menu,
                size: 40,
                color: Colors.orange,
              ),
      ),
    );
  }

  Widget _buildUpiIcons() {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.15),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          _buildUpiIcon("G", const Color(0xFF4285F4)), // GPay blue
          const SizedBox(width: 12),
          _buildUpiIcon("₱", const Color(0xFF5F259F)), // PhonePe purple
          const SizedBox(width: 12),
          _buildUpiIcon("P", const Color(0xFF00BAF2)), // Paytm blue
          const SizedBox(width: 12),
          _buildUpiIcon("B", const Color(0xFFFF6C37)), // BHIM orange
        ],
      ),
    );
  }

  Widget _buildUpiIcon(String letter, Color color) {
    return Container(
      width: 36,
      height: 36,
      decoration: BoxDecoration(
        color: color,
        shape: BoxShape.circle,
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.2),
            blurRadius: 4,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      alignment: Alignment.center,
      child: Text(
        letter,
        style: const TextStyle(
          fontSize: 18,
          fontWeight: FontWeight.bold,
          color: AppColors.white,
        ),
      ),
    );
  }

  Widget _buildUpiId() {
    final upiId = controller.userOrderController.paymentSettings.value?.upiId;

    if (upiId == null || upiId.isEmpty) {
      return const SizedBox.shrink();
    }

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.2),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
          color: Colors.white.withOpacity(0.3),
          width: 1,
        ),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Icon(
            Icons.account_balance_wallet,
            color: AppColors.white,
            size: 18,
          ),
          const SizedBox(width: 8),
          Text(
            upiId,
            style: const TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.w600,
              color: AppColors.white,
              letterSpacing: 0.5,
            ),
          ),
        ],
      ),
    );
  }
}
