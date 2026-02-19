import 'dart:io';
import 'package:vfoods/features/jarro_user/user%20payment/controller/payment_controller.dart';
import '../../../../core/helpers/exports.dart';

class PaymentSubmissionBottomSheet extends GetView<UserPaymentController> {
  const PaymentSubmissionBottomSheet({super.key});

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: const BoxDecoration(
        color: AppColors.white,
        borderRadius: BorderRadius.only(
          topLeft: Radius.circular(24),
          topRight: Radius.circular(24),
        ),
      ),
      child: SafeArea(
        child: SingleChildScrollView(
          keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
          padding: EdgeInsets.only(
            bottom: MediaQuery.of(context).viewInsets.bottom + 20,
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _buildHeader(),
              const Divider(height: 1),
              Padding(
                padding: const EdgeInsets.all(20),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _buildTotalAmountDisplay(),
                    verticalSpace20,
                    _buildScreenshotSection(),
                    verticalSpace20,
                    _buildCommentsSection(),
                    verticalSpace24,
                    _buildSubmitButton(),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildHeader() {
    return Padding(
      padding: const EdgeInsets.all(20),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: AppColors.green.withOpacity(0.1),
              borderRadius: BorderRadius.circular(12),
            ),
            child: const Icon(
              Icons.receipt_long,
              color: AppColors.green,
              size: 24,
            ),
          ),
          horizontalSpace12,
          const Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  AppStrings.submitPaymentProof,
                  style: f18BoldBlack,
                ),
                Text(
                  AppStrings.uploadScreenshotForVerification,
                  style: f12RegularGrey,
                ),
              ],
            ),
          ),
          IconButton(
            onPressed: () => Get.back(),
            icon: const Icon(Icons.close, color: AppColors.grey),
          ),
        ],
      ),
    );
  }

  Widget _buildTotalAmountDisplay() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 20),
      decoration: BoxDecoration(
        color: AppColors.green.withOpacity(0.05),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppColors.green.withOpacity(0.2)),
      ),
      child: Column(
        children: [
          const Text(
            AppStrings.totalAmountToPay,
            style: TextStyle(
              fontSize: 14,
              color: AppColors.grey,
              fontWeight: FontWeight.w500,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            "₹${controller.totalAmount.value.toStringAsFixed(2)}",
            style: const TextStyle(
              fontSize: 24,
              color: AppColors.green,
              fontWeight: FontWeight.bold,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildScreenshotSection() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            const Text(
              AppStrings.paymentScreenshot,
              style: f16BoldBlack,
            ),
            horizontalSpace5,
            const Text(
              "*",
              style: TextStyle(color: AppColors.red, fontSize: 16),
            ),
          ],
        ),
        verticalSpace12,
        Obx(() {
          if (controller.selectedScreenshot.value != null) {
            return _buildSelectedImage();
          }
          return _buildImagePicker();
        }),
      ],
    );
  }

  Widget _buildSelectedImage() {
    return Stack(
      children: [
        ClipRRect(
          borderRadius: BorderRadius.circular(12),
          child: kIsWeb
              ? Image.network(
                  controller.selectedScreenshot.value!.path,
                  height: 250,
                  width: double.infinity,
                  fit: BoxFit.cover,
                )
              : Image.file(
                  File(controller.selectedScreenshot.value!.path),
                  height: 250,
                  width: double.infinity,
                  fit: BoxFit.cover,
                ),
        ),
        Positioned(
          top: 8,
          right: 8,
          child: InkWell(
            onTap: controller.removeScreenshot,
            child: Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: AppColors.red,
                shape: BoxShape.circle,
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.3),
                    blurRadius: 8,
                  ),
                ],
              ),
              child: const Icon(
                Icons.close,
                color: AppColors.white,
                size: 20,
              ),
            ),
          ),
        ),
        Positioned(
          bottom: 8,
          left: 8,
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
            decoration: BoxDecoration(
              color: AppColors.green,
              borderRadius: BorderRadius.circular(20),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withOpacity(0.2),
                  blurRadius: 4,
                ),
              ],
            ),
            child: const Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(Icons.check_circle, color: AppColors.white, size: 16),
                SizedBox(width: 4),
                Text(
                  AppStrings.selected,
                  style: TextStyle(
                    color: AppColors.white,
                    fontSize: 12,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildImagePicker() {
    return Row(
      children: [
        Expanded(
          child: _buildPickerButton(
            icon: Icons.photo_library,
            label: AppStrings.gallery,
            onTap: controller.pickScreenshot,
          ),
        ),
        if (!kIsWeb) ...[
          horizontalSpace12,
          Expanded(
            child: _buildPickerButton(
              icon: Icons.camera_alt,
              label: AppStrings.camera,
              onTap: controller.takeScreenshot,
            ),
          ),
        ],
      ],
    );
  }

  Widget _buildPickerButton({
    required IconData icon,
    required String label,
    required VoidCallback onTap,
  }) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(12),
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 20, horizontal: 12),
        decoration: BoxDecoration(
          border: Border.all(color: AppColors.green.withOpacity(0.3), width: 2),
          borderRadius: BorderRadius.circular(12),
          color: AppColors.green.withOpacity(0.05),
        ),
        child: Column(
          children: [
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: AppColors.green.withOpacity(0.1),
                shape: BoxShape.circle,
              ),
              child: Icon(icon, color: AppColors.green, size: 28),
            ),
            verticalSpace8,
            Text(
              label,
              style: const TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.w600,
                color: AppColors.black,
              ),
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildCommentsSection() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          AppStrings.comments,
          style: f14SemiboldBlack,
        ),
        verticalSpace8,
        TextField(
          controller: controller.commentsController,
          maxLines: 3,
          maxLength: 200,
          decoration: InputDecoration(
            hintText: AppStrings.addAnyCommentsAboutYourPayment,
            hintStyle: f12RegularGrey,
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: const BorderSide(color: AppColors.grey300),
            ),
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: const BorderSide(color: AppColors.grey300),
            ),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: const BorderSide(color: AppColors.green, width: 2),
            ),
            filled: true,
            fillColor: AppColors.grey100,
            contentPadding: const EdgeInsets.all(12),
          ),
        ),
      ],
    );
  }

  Widget _buildSubmitButton() {
    return Obx(() {
      final isSubmitting = controller.isSubmitting.value;
      final hasScreenshot = controller.selectedScreenshot.value != null;

      return SizedBox(
        width: double.infinity,
        child: ElevatedButton(
          onPressed:
              hasScreenshot && !isSubmitting ? controller.submitPayment : null,
          style: ElevatedButton.styleFrom(
            backgroundColor: AppColors.green,
            disabledBackgroundColor: AppColors.grey300,
            padding: const EdgeInsets.symmetric(vertical: 16),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12),
            ),
            elevation: hasScreenshot ? 4 : 0,
            shadowColor: AppColors.green.withOpacity(0.4),
          ),
          child: isSubmitting
              ? const SizedBox(
                  height: 20,
                  width: 20,
                  child: CircularProgressIndicator(
                    strokeWidth: 2,
                    valueColor: AlwaysStoppedAnimation<Color>(AppColors.white),
                  ),
                )
              : Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    const Icon(Icons.send, color: AppColors.white, size: 20),
                    horizontalSpace8,
                    const Text(
                      AppStrings.submitPayment,
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                        color: AppColors.white,
                      ),
                    ),
                  ],
                ),
        ),
      );
    });
  }
}
