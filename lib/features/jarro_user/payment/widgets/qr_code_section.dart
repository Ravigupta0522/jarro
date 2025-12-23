import 'package:vfoods/features/jarro_user/payment/controller/payment_controller.dart';
import '../../../../core/helpers/exports.dart';

class QrCodeSectionWithButton extends GetView<PaymentController> {
  const QrCodeSectionWithButton({super.key});

  @override
  Widget build(BuildContext context) {
    return const _QrCodeContent();
  }
}

class _QrCodeContent extends GetView<PaymentController> {
  const _QrCodeContent();

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
        child: Column(
          children: [
            RepaintBoundary(
              key: controller.qrKey,
              child: _buildGradientCard(),
            ),
            verticalSpace20,
            _buildActionButtons(),
          ],
        ),
      ),
    );
  }

  // ================= MAIN GRADIENT CARD =================

  Widget _buildGradientCard() {
    final restaurant =
        controller.userOrderController.qrInfoResponse.value?.table?.restaurant;

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(vertical: 25, horizontal: 20),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [
            Color(0xFF1A237E), // Deep Blue/Indigo
            Color(0xFF3949AB), // Lighter Indigo
            Color(0xFF9FA8DA), // Periwinkle
          ],
        ),
        borderRadius: BorderRadius.circular(24),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.2),
            blurRadius: 15,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          // Logo
          _buildLogo(restaurant?.logoUrl),
          verticalSpace10,

          // Restaurant Name
          Text(
            restaurant?.name ?? 'Restaurant Name',
            style: const TextStyle(
              fontSize: 22,
              fontWeight: FontWeight.bold,
              color: Colors.white,
            ),
            textAlign: TextAlign.center,
          ),
          verticalSpace10,

          // Header Text
          // const Text(
          //   AppStrings.scanQrToPay,
          //   style: TextStyle(
          //     fontSize: 16,
          //     fontWeight: FontWeight.w600,
          //     color: Colors.white,
          //   ),
          //   textAlign: TextAlign.center,
          // ),
          // verticalSpace5,
          // const Text(
          //   AppStrings.useAnyUpiApp,
          //   style: TextStyle(
          //     fontSize: 13,
          //     color: Colors.white70,
          //   ),
          //   textAlign: TextAlign.center,
          // ),
          // verticalSpace15,

          // Total Amount Badge
          _buildTotalAmountBadge(),
          verticalSpace20,

          // QR Code Container
          _buildQrContainer(),
          verticalSpace20,

          // Scan to Experience
          const Text(
            AppStrings.scanAndPaySecurely,
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.w600,
              color: Colors.white,
            ),
          ),
          verticalSpace5,

          // Subtitle
          Text(
            "${AppStrings.scanQrToPay}\n${AppStrings.useAnyUpiApp}",
            textAlign: TextAlign.center,
            style: const TextStyle(
              fontSize: 14,
              color: Colors.white70,
              height: 1.4,
            ),
          ),
          verticalSpace20,

          // Special Instructions (Comments)
          if (controller
              .userOrderController.instructionCntr.text.isNotEmpty) ...[
            Container(
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: Colors.white.withOpacity(0.1),
                borderRadius: BorderRadius.circular(8),
                border: Border.all(color: Colors.white24),
              ),
              child: Column(
                children: [
                  const Text(
                    "Note:",
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.bold,
                      color: Colors.amber,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    controller.userOrderController.instructionCntr.text,
                    textAlign: TextAlign.center,
                    style: const TextStyle(
                      fontSize: 13,
                      color: Colors.white,
                      fontStyle: FontStyle.italic,
                    ),
                  ),
                ],
              ),
            ),
            verticalSpace20,
          ],

          // Powered By
          const Text(
            AppStrings.jarroMessage,
            style: TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.bold,
              color: Colors.white54,
            ),
          ),
        ],
      ),
    );
  }

  // ================= COMPONENTS =================

  Widget _buildLogo(String? url) {
    return Container(
      width: 80,
      height: 80,
      decoration: BoxDecoration(
        color: Colors.white,
        shape: BoxShape.circle,
        border: Border.all(color: Colors.amber, width: 2),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.2),
            blurRadius: 10,
            offset: const Offset(0, 4),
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

  Widget _buildTotalAmountBadge() {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [
            Colors.white.withOpacity(0.2),
            Colors.white.withOpacity(0.1)
          ],
        ),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: Colors.white30),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Icon(Icons.receipt_long, color: Colors.white, size: 18),
          horizontalSpace8,
          Obx(() => Text(
                "Total: ₹${controller.totalAmount.value.toStringAsFixed(2)}",
                style: const TextStyle(
                  color: Colors.white,
                  fontWeight: FontWeight.bold,
                  fontSize: 16,
                ),
              )),
        ],
      ),
    );
  }

  Widget _buildQrContainer() {
    final qrImage =
        controller.userOrderController.paymentSettings.value?.upiQrCodeUrl;

    return Container(
      padding: const EdgeInsets.all(15),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
      ),
      child: qrImage != null
          ? ClipRRect(
              borderRadius: BorderRadius.circular(12),
              child: Image.network(
                qrImage,
                width: 200,
                height: 200,
                fit: BoxFit.cover,
              ),
            )
          : SizedBox(
              width: 200,
              height: 200,
              child: Center(
                child: Lottie.asset(
                  Assets.lottie.emptyCart.path, // Placeholder or loading
                  width: 100,
                ),
              ),
            ),
    );
  }

  // ================= ACTION BUTTONS =================

  Widget _buildActionButtons() {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        _buildActionButton(
          icon: Icons.download_rounded,
          label: AppStrings.downloadQrCode,
          onPressed: controller.downloadQr,
        ),
        horizontalSpace20,
        _buildActionButton(
          icon: Icons.share_rounded,
          label: AppStrings.shareQrCode,
          onPressed: controller.shareQr,
        ),
      ],
    );
  }

  Widget _buildActionButton({
    required IconData icon,
    required String label,
    required VoidCallback? onPressed,
  }) {
    final isDisabled = onPressed == null;

    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onPressed,
        borderRadius: BorderRadius.circular(12),
        splashColor: AppColors.green.withOpacity(0.2),
        highlightColor: AppColors.green.withOpacity(0.1),
        child: Ink(
          decoration: _actionButtonDecoration(isDisabled),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(
                  icon,
                  size: 20,
                  color: isDisabled ? AppColors.grey : AppColors.green,
                ),
                horizontalSpace8,
                Text(
                  label,
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w600,
                    color: isDisabled ? AppColors.grey : AppColors.black,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  BoxDecoration _actionButtonDecoration(bool disabled) {
    return BoxDecoration(
      color: disabled ? AppColors.grey200 : AppColors.grey100,
      borderRadius: BorderRadius.circular(12),
      border: Border.all(
        color: disabled ? AppColors.grey200 : AppColors.grey300,
      ),
    );
  }
}
