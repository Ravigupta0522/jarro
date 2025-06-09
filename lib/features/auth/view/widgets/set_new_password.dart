import 'package:vfoods/core/helpers/exports.dart';

class SetNewPasswordWidget extends GetWidget<AuthController> {
  const SetNewPasswordWidget({super.key});

  @override
  Widget build(BuildContext context) {
    return ListView(
      children: [
        verticalSpace20,
        const Center(
          child: Text(
            AppStrings.setNewPassword,
            style: f22SemiboldBlack,
          ),
        ),
        Assets.svg.setNewPassword.svg(height: 300),
        AppTextField(
          textEditingController: controller.newPasswordctrl,
          hintText: AppStrings.password,
          titleText: AppStrings.newPassword,
        ),
        const SizedBox(
          height: 20,
        ),
        AppTextField(
          textEditingController: controller.confirmPasswordctrl,
          hintText: AppStrings.confirmPassword,
          titleText: AppStrings.confirmPassword,
        ),
        const SizedBox(
          height: 20,
        ),
        PrimaryButton(
          onPressed: () {
            if (validateNewPassword()) {
              controller.forgotPassword();
            }
          },
          text: AppStrings.submit,
        ),
      ],
    );
  }

  bool validateNewPassword() {
    // Check if new password is empty
    if (controller.newPasswordctrl.text.trim().isEmpty) {
      Helpers.showSnackBar(AppStrings.enterNewPassword);
      return false;
    }

    // Check if confirm password is empty
    if (controller.confirmPasswordctrl.text.trim().isEmpty) {
      Helpers.showSnackBar(AppStrings.confirmNewPassword);
      return false;
    }

    // Check new password length
    if (controller.newPasswordctrl.text.trim().length < 6) {
      // Adjust minimum length as needed
      Helpers.showSnackBar(AppStrings.passwordLengthError);
      return false;
    }

    // Check if new password and confirm password match
    if (controller.newPasswordctrl.text.trim() !=
        controller.confirmPasswordctrl.text.trim()) {
      Helpers.showSnackBar(AppStrings.passwordsDoNotMatch);
      return false;
    }

    return true;
  }
}
