import 'package:vfoods/core/helpers/exports.dart';

class ConfirmationDialog extends StatelessWidget {
  const ConfirmationDialog({
    super.key,
    required this.onConfirm,
    this.title = AppStrings.confirmationTitle,
    this.message = AppStrings.confirmationMessage,
    this.confirmText = AppStrings.yes,
    this.cancelText = AppStrings.no,
    this.confirmColor = AppColors.primary,
    this.cancelColor = AppColors.red,
  });

  final VoidCallback onConfirm;
  final String title;
  final String message;
  final String confirmText;
  final String cancelText;
  final Color confirmColor;
  final Color cancelColor;

  @override
  Widget build(BuildContext context) {
    return Dialog(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
      child: Container(
        padding: const EdgeInsets.all(16),
        width: Helpers.isDesktop ? 400 : double.infinity,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            headerText(),
            const SizedBox(height: 10),
            messageText(),
            const SizedBox(height: 20),
            actionButtons(),
          ],
        ),
      ),
    );
  }

  Text headerText() {
    return Text(
      title,
      style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
      textAlign: TextAlign.center,
    );
  }

  Text messageText() {
    return Text(
      message,
      style: const TextStyle(fontSize: 16),
      textAlign: TextAlign.center,
    );
  }

  Row actionButtons() {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceEvenly,
      children: [
        OutlinedPrimaryButton(
          onPressed: Get.back,
          text: cancelText,
          width: 80,
        ),
        PrimaryButton(
          width: 80,
          onPressed: () {
            Get.back();
            onConfirm();
          },
          text: confirmText,
          backgroundColor: confirmColor,
        ),
      ],
    );
  }
}
