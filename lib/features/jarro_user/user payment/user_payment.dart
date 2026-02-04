import 'package:vfoods/features/jarro_user/user%20payment/controller/payment_controller.dart';
import 'package:vfoods/features/jarro_user/user%20payment/widgets/payment_submission_form.dart';
import 'package:vfoods/features/jarro_user/user%20payment/widgets/shareable_qr_widget.dart';
import '../../../core/helpers/exports.dart';

class UserPaymentScreen extends GetView<UserPaymentController> {
  const UserPaymentScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.white,
      appBar: AppBar(
        foregroundColor: AppColors.white,
        backgroundColor: AppColors.green,
        title: const Text(
          AppStrings.payment,
          style: TextStyle(
            color: AppColors.white,
            fontSize: 20,
            fontWeight: FontWeight.bold,
          ),
        ),
      ),
      body: Stack(
        children: [
          SafeArea(
            child: _buildBody(),
          ),
          // Hidden shareable QR widget for capture (positioned offscreen)
          Positioned(
            left: -10000,
            top: -10000,
            child: RepaintBoundary(
              key: controller.shareableQrKey,
              child: const ShareableQrWidget(),
            ),
          ),
        ],
      ),
    );
  }

  // -------------------- BODY --------------------

  Widget _buildBody() {
    return Obx(() {
      final qrImage =
          controller.userOrderController.paymentSettings.value?.upiQrCodeUrl;
      final upiId = controller.userOrderController.paymentSettings.value?.upiId;

      // Check if payment settings are not available
      final bool hasPaymentSettings = (qrImage != null && qrImage.isNotEmpty) ||
          (upiId != null && upiId.isNotEmpty);

      if (!hasPaymentSettings) {
        return _buildCounterPaymentMessage();
      }

      return Stack(
        children: [
          // Main scrollable content
          SingleChildScrollView(
            child: Center(
              child: Padding(
                padding: const EdgeInsets.only(
                  left: 20,
                  right: 20,
                  top: 20,
                  bottom: 100,
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: [
                    _buildRestaurantLogo(),
                    verticalSpace5,
                    _buildRestaurantName(),
                    verticalSpace20,
                    _buildTotalAmount(),
                    verticalSpace5,
                    _buildQrCodeCard(),
                    verticalSpace20,
                    _buildInstructions(),
                    verticalSpace5,
                    _buildPoweredBy(),
                    verticalSpace20,
                  ],
                ),
              ),
            ),
          ),
          // Fixed submit button at bottom
          Positioned(
            left: 0,
            right: 0,
            bottom: 0,
            child: Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: AppColors.white,
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.05),
                    blurRadius: 10,
                    offset: const Offset(0, -2),
                  ),
                ],
              ),
              child: SafeArea(
                child: _buildSubmitButton(),
              ),
            ),
          ),
          // Share/Download button - positioned top-right
          Positioned(
            top: 16,
            right: 16,
            child: SafeArea(
              child: _buildShareButton(),
            ),
          ),
        ],
      );
    });
  }

  Widget _buildShareButton() {
    final bool isDesktop = GetPlatform.isDesktop;

    return Obx(() {
      if (controller.isProcessing.value) {
        return Container(
          padding: const EdgeInsets.all(12),
          decoration: const BoxDecoration(
            color: AppColors.white,
            shape: BoxShape.circle,
          ),
          child: const SizedBox(
            height: 24,
            width: 24,
            child: CircularProgressIndicator(
              strokeWidth: 2,
              valueColor: AlwaysStoppedAnimation<Color>(AppColors.primary),
            ),
          ),
        );
      }

      return Material(
        color: AppColors.white,
        shape: const CircleBorder(),
        elevation: 4,
        child: InkWell(
          customBorder: const CircleBorder(),
          onTap: isDesktop ? controller.downloadQr : controller.shareQr,
          child: Padding(
            padding: const EdgeInsets.all(12),
            child: Icon(
              isDesktop ? Icons.download_rounded : Icons.share_rounded,
              size: 24,
              color: AppColors.black,
            ),
          ),
        ),
      );
    });
  }

  // -------------------- COUNTER PAYMENT MESSAGE --------------------

  Widget _buildCounterPaymentMessage() {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24.0),
        child: SingleChildScrollView(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              _buildRestaurantLogo(),
              verticalSpace20,
              _buildRestaurantName(),

              verticalSpace30,
              // Total Amount
              _buildTotalAmount(),

              verticalSpace20,
              // Instructions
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
              _buildPoweredBy(),
            ],
          ),
        ),
      ),
    );
  }

  // -------------------- RESTAURANT LOGO --------------------

  Widget _buildRestaurantLogo() {
    return Obx(() {
      final restaurant = controller
          .userOrderController.qrInfoResponse.value?.table?.restaurant;
      var logoUrl = restaurant?.logoUrl;

      // Add base URL if logo URL is relative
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
                  errorBuilder: (_, __, ___) {
                    if (kDebugMode) {
                      print("Logo load error for URL: $logoUrl");
                    }
                    return const Icon(
                      Icons.restaurant_menu,
                      size: 40,
                      color: AppColors.primary,
                    );
                  },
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

  // -------------------- RESTAURANT NAME --------------------

  Widget _buildRestaurantName() {
    final restaurant =
        controller.userOrderController.qrInfoResponse.value?.table?.restaurant;

    return Text(
      restaurant?.name ?? AppStrings.defaultRestaurantName,
      style: f16BoldBlack,
      textAlign: TextAlign.center,
    );
  }

  // -------------------- TOTAL AMOUNT --------------------

  Widget _buildTotalAmount() {
    return Obx(() {
      return Container(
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
            const Icon(
              Icons.receipt_long,
              color: AppColors.black,
              size: 20,
            ),
            horizontalSpace8,
            Text(
              "${AppStrings.totalAmount}: ₹${controller.totalAmount.value.toStringAsFixed(2)}",
              style: f16BoldBlack,
            ),
          ],
        ),
      );
    });
  }

  // -------------------- QR CODE CARD --------------------

  Widget _buildQrCodeCard() {
    final qrImage =
        controller.userOrderController.paymentSettings.value?.upiQrCodeUrl;

    return RepaintBoundary(
      key: controller.qrKey,
      child: Container(
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          color: AppColors.white,
          borderRadius: BorderRadius.circular(20),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.1),
              blurRadius: 20,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            qrImage != null
                ? ClipRRect(
                    borderRadius: BorderRadius.circular(12),
                    child: Image.network(
                      qrImage,
                      width: 260,
                      height: 260,
                      fit: BoxFit.cover,
                    ),
                  )
                : const SizedBox(
                    width: 260,
                    height: 260,
                    child: Center(
                      child: CircularProgressIndicator(),
                    ),
                  ),
            verticalSpace12,
            _buildUpiId(),
          ],
        ),
      ),
    );
  }

  // -------------------- INSTRUCTIONS --------------------

  Widget _buildInstructions() {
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
        const Text(AppStrings.useAnyUpiApp, style: f14RegularBlack)
      ],
    );
  }

  Widget _buildUpiId() {
    final upiId = controller.userOrderController.paymentSettings.value?.upiId;

    if (upiId == null || upiId.isEmpty) {
      return const SizedBox.shrink();
    }

    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        const Icon(
          Icons.account_balance_wallet,
          color: AppColors.primary,
          size: 16,
        ),
        horizontalSpace5,
        Text(upiId, style: f18BoldBlack),
      ],
    );
  }
  // -------------------- SUBMIT BUTTON --------------------

  Widget _buildSubmitButton() {
    return Obx(() {
      final status = controller.paymentVerificationStatus.value;

      if (status == 'verified') {
        return Container(
          width: double.infinity,
          padding: const EdgeInsets.symmetric(vertical: 16),
          decoration: BoxDecoration(
            color: AppColors.green.withOpacity(0.1),
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: AppColors.green),
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Icon(Icons.check_circle_rounded, color: AppColors.green),
              horizontalSpace8,
              const Text(
                AppStrings.paymentVerifiedOrderCompleted,
                style: TextStyle(
                  color: AppColors.green,
                  fontWeight: FontWeight.bold,
                  fontSize: 16,
                ),
              ),
            ],
          ),
        );
      }

      if (status == 'pending') {
        return Container(
          width: double.infinity,
          padding: const EdgeInsets.symmetric(vertical: 16),
          decoration: BoxDecoration(
            color: AppColors.orange.withOpacity(0.1),
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: AppColors.orange),
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const SizedBox(
                height: 20,
                width: 20,
                child: CircularProgressIndicator(
                  strokeWidth: 2,
                  valueColor: AlwaysStoppedAnimation<Color>(AppColors.orange),
                ),
              ),
              horizontalSpace12,
              const Text(
                AppStrings.verificationPending,
                style: TextStyle(
                  color: AppColors.orange,
                  fontWeight: FontWeight.bold,
                  fontSize: 16,
                ),
              ),
            ],
          ),
        );
      }

      return PrimaryButton(
        onPressed: () {
          _showPaymentSubmissionBottomSheet();
        },
        text: AppStrings.submitPaymentProof,
      );
    });
  }

  void _showPaymentSubmissionBottomSheet() {
    Get.bottomSheet(
      const PaymentSubmissionBottomSheet(),
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      isDismissible: true,
      enableDrag: true,
    );
  }

  // -------------------- POWERED BY --------------------

  Widget _buildPoweredBy() {
    return const Text(
      AppStrings.poweredByJarro,
      style: TextStyle(
        fontSize: 12,
        color: AppColors.grey,
      ),
    );
  }
}
