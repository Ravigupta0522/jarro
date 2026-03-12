import 'package:vfoods/core/helpers/exports.dart';

class ConfirmationDialog extends StatelessWidget {
  const ConfirmationDialog({
    super.key,
    required this.onConfirm,
    this.title,
    this.message,
    this.confirmText,
    this.cancelText,
    this.confirmColor = AppColors.red,
    this.icon = Icons.priority_high_rounded,
    this.iconColor = AppColors.red,
    this.showCancelButton = true,
  });

  final VoidCallback onConfirm;
  final String? title;
  final String? message;
  final String? confirmText;
  final String? cancelText;
  final Color confirmColor;
  final IconData icon;
  final Color iconColor;
  final bool showCancelButton;

  @override
  Widget build(BuildContext context) {
    return Dialog(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
      backgroundColor: Colors.transparent,
      elevation: 0,
      child: Container(
        width: 380, // Fixed width for nice presentation
        padding: const EdgeInsets.all(24),
        decoration: BoxDecoration(
          color: AppColors.white,
          borderRadius: BorderRadius.circular(24),
          boxShadow: [
            BoxShadow(
              color: AppColors.black.withOpacity(0.15),
              blurRadius: 20,
              offset: const Offset(0, 10),
            ),
          ],
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            // Icon Badge
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: iconColor.withOpacity(0.1),
                shape: BoxShape.circle,
              ),
              child: Icon(icon, size: 32, color: iconColor),
            ),

            verticalSpace20,

            // Title
            Text(
              title ?? AppStrings.confirmationTitle.tr,
              style: f20BoldBlack,
              textAlign: TextAlign.center,
            ),

            verticalSpace8,

            // Message
            Text(
              message ?? AppStrings.confirmationMessage.tr,
              style: f14RegularGrey,
              textAlign: TextAlign.center,
            ),

            verticalSpace24,

            // Buttons
            showCancelButton
                ? Row(
                    children: [
                      Expanded(
                        child: OutlinedButton(
                          onPressed: () => Get.back(),
                          style: OutlinedButton.styleFrom(
                            padding: const EdgeInsets.symmetric(vertical: 14),
                            side: BorderSide(
                                color: AppColors.grey.withOpacity(0.3)),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(12),
                            ),
                            foregroundColor: AppColors.black,
                          ),
                          child: Text(cancelText ?? AppStrings.no.tr,
                              style: f14BoldBlack),
                        ),
                      ),
                      horizontalSpace12,
                      Expanded(
                        child: ElevatedButton(
                          onPressed: () {
                            Get.back();
                            onConfirm();
                          },
                          style: ElevatedButton.styleFrom(
                            backgroundColor: confirmColor,
                            padding: const EdgeInsets.symmetric(vertical: 14),
                            elevation: 0,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(12),
                            ),
                          ),
                          child: Text(confirmText ?? AppStrings.yes.tr,
                              style: f14BoldWhite),
                        ),
                      ),
                    ],
                  )
                : SizedBox(
                    width: double.infinity,
                    child: ElevatedButton(
                      onPressed: () {
                        Get.back();
                        onConfirm();
                      },
                      style: ElevatedButton.styleFrom(
                        backgroundColor: confirmColor,
                        padding: const EdgeInsets.symmetric(vertical: 14),
                        elevation: 0,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                      child: Text(confirmText ?? AppStrings.yes.tr,
                          style: f14BoldWhite),
                    ),
                  ),
          ],
        ),
      ),
    );
  }
}
