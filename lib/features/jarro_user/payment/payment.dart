import 'package:vfoods/features/jarro_user/payment/controller/payment_controller.dart';
import 'package:vfoods/features/jarro_user/payment/widgets/qr_code_section.dart';
import '../../../core/helpers/exports.dart';

class UserPaymentScreen extends GetView<UserPaymentController> {
  const UserPaymentScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.white,
      appBar: _buildAppBar(),
      body: _buildBody(),
    );
  }

  // -------------------- ROOT BODY --------------------

  Widget _buildBody() {
    final maxWidth = Helpers.isDesktop ? 900.0 : double.infinity;

    return Center(
      child: ConstrainedBox(
        constraints: BoxConstraints(maxWidth: maxWidth),
        child: Column(
          children: [
            Expanded(child: _buildScrollableContent()),
            Padding(
              padding: const EdgeInsets.only(bottom: 20),
              child: _buildSecureFooter(),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildScrollableContent() {
    return SingleChildScrollView(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          _buildQrCard(),
        ],
      ),
    );
  }

  // -------------------- APP BAR --------------------

  AppBar _buildAppBar() {
    return AppBar(
      backgroundColor: AppColors.white,
      elevation: 0,
      leading: IconButton(
        icon: const Icon(Icons.arrow_back, color: AppColors.black),
        onPressed: Get.back,
      ),
      title: const Text(AppStrings.payments, style: f20BoldBlack),
      actions: [_buildSecureBadge()],
    );
  }

  Widget _buildSecureBadge() {
    return Padding(
      padding: const EdgeInsets.only(right: 16),
      child: Row(
        children: [
          const Icon(Icons.lock_rounded, size: 16, color: AppColors.green),
          horizontalSpace5,
          const Text(AppStrings.secure100, style: f12BoldGreen),
        ],
      ),
    );
  }

  // -------------------- QR CARD --------------------

  Widget _buildQrCard() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: _whiteCardDecoration(),
      child: const QrCodeSectionWithButton(),
    );
  }

  BoxDecoration _whiteCardDecoration() {
    return BoxDecoration(
      color: AppColors.white,
      borderRadius: BorderRadius.circular(16),
      boxShadow: [
        BoxShadow(
          color: Colors.black.withOpacity(0.08),
          blurRadius: 20,
          offset: const Offset(0, 4),
        ),
      ],
    );
  }

  // -------------------- FOOTER --------------------

  Widget _buildSecureFooter() {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        const Icon(Icons.lock_rounded, size: 16, color: AppColors.grey),
        horizontalSpace5,
        const Text(AppStrings.secureFooter, style: f12RegularWhite),
      ],
    );
  }
}
