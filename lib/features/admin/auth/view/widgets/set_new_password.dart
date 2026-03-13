import 'package:vfoods/core/helpers/exports.dart';

class SetNewPasswordWidget extends GetWidget<AuthController> {
  const SetNewPasswordWidget({super.key});

  @override
  Widget build(BuildContext context) {
    return ListView(
      children: [
        verticalSpace20,
        headerText(),
        Assets.svg.setNewPassword.svg(height: 300),
        newPassTextfield(),
        verticalSpace20,
        confirmPassTextfield(),
        verticalSpace20,
        submitButton(),
      ],
    );
  }

  PrimaryButton submitButton() {
    return PrimaryButton(
      onPressed: () {
        if (validateNewPassword()) {
          controller.forgotPassword();
        }
      },
      text: AppStrings.submit.tr,
    );
  }

  AppTextField confirmPassTextfield() {
    return AppTextField(
      textEditingController: controller.confirmPasswordCtrl,
      hintText: AppStrings.confirmPassword.tr,
      titleText: AppStrings.confirmPassword.tr,
    );
  }

  AppTextField newPassTextfield() {
    return AppTextField(
      textEditingController: controller.newPasswordCtrl,
      hintText: AppStrings.password.tr,
      titleText: AppStrings.newPassword.tr,
    );
  }

  Center headerText() {
    return Center(
      child: Text(
        AppStrings.setNewPassword.tr,
        style: const TextStyle(
          fontSize: 22,
          fontWeight: FontWeight.w600,
          color: AppColors.black,
        ),
      ),
    );
  }

  bool validateNewPassword() {
    // Check if new password is empty
    if (controller.newPasswordCtrl.text.trim().isEmpty) {
      Helpers.showSnackBar(AppStrings.enterNewPassword.tr);
      return false;
    }

    // Check if confirm password is empty
    if (controller.confirmPasswordCtrl.text.trim().isEmpty) {
      Helpers.showSnackBar(AppStrings.confirmNewPassword.tr);
      return false;
    }

    // Check new password length
    if (controller.newPasswordCtrl.text.trim().length < 6) {
      // Adjust minimum length as needed
      Helpers.showSnackBar(AppStrings.passwordLengthError.tr);
      return false;
    }

    // Check if new password and confirm password match
    if (controller.newPasswordCtrl.text.trim() !=
        controller.confirmPasswordCtrl.text.trim()) {
      Helpers.showSnackBar(AppStrings.passwordsDoNotMatch.tr);
      return false;
    }

    return true;
  }
}
