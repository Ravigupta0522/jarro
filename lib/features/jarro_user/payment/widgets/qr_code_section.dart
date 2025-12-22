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
            _buildQrContainer(),
            verticalSpace20,
            _buildActionButtons(),
          ],
        ),
      ),
    );
  }

  // ================= QR SECTION =================

  Widget _buildQrContainer() {
    return RepaintBoundary(
      key: controller.qrKey,
      child: Container(
        padding: const EdgeInsets.all(12),
        decoration: _qrContainerDecoration(),
        child: Column(
          children: [
            _buildQrImage(),
            verticalSpace8,
            _buildQrText(),
          ],
        ),
      ),
    );
  }

  Widget _buildQrImage() {
    final qrImage =
        controller.userOrderController.paymentSettings.value?.upiQrCodeUrl;
    return ClipRRect(
      borderRadius: BorderRadius.circular(12),
      child: qrImage != null
          ? Image.network(
              qrImage,
              width: 250,
              height: 250,
              fit: BoxFit.fill,
            )
          : const SizedBox.shrink(),
    );
  }

  Widget _buildQrText() {
    return const Text(
      AppStrings.scanQrToPay,
      textAlign: TextAlign.center,
      style: f12RegularGrey,
    );
  }

  BoxDecoration _qrContainerDecoration() {
    return BoxDecoration(
      color: AppColors.white,
      borderRadius: BorderRadius.circular(16),
      border: Border.all(color: AppColors.grey300, width: 2),
      boxShadow: [
        BoxShadow(
          color: Colors.black.withOpacity(0.05),
          blurRadius: 10,
          spreadRadius: 2,
          offset: const Offset(0, 4),
        ),
      ],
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
                _buildActionIcon(icon, isDisabled),
                horizontalSpace8,
                _buildActionText(label, isDisabled),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildActionIcon(IconData icon, bool disabled) {
    return Icon(
      icon,
      size: 20,
      color: disabled ? AppColors.grey : AppColors.green,
    );
  }

  Widget _buildActionText(String label, bool disabled) {
    return Text(
      label,
      style: TextStyle(
        fontSize: 16,
        fontWeight: FontWeight.w600,
        color: disabled ? AppColors.grey : AppColors.black,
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
