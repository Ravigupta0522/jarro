import 'package:vfoods/core/helpers/exports.dart';

class ForgotPasswordWidget extends GetWidget<AuthController> {
  const ForgotPasswordWidget({super.key});

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.all(20),
      children: [
        verticalSpace20,
        headerText(),
        verticalSpace10,
        Assets.svg.forgotPasswordAmico.svg(height: 300),
        emailTextfield(),
        verticalSpace20,
        otpTextfield(),
        verticalSpace20,
        submitbutton(),
      ],
    );
  }

  Obx submitbutton() {
    return Obx(() => PrimaryButton(
          onPressed: () {
            if (controller.otpResponse() == null) {
              if (validateEmail()) controller.sendForgetOtp();
            } else {
              if (validateOtp()) controller.verifyOtp();
            }
          },
          text: controller.otpResponse() == null
              ? AppStrings.sendOtp.tr
              : AppStrings.verifyOtp.tr,
        ));
  }

  Obx otpTextfield() {
    return Obx(() => Visibility(
          visible: controller.otpResponse() != null,
          child: AppTextField(
            textEditingController: controller.otpCtrl,
            hintText: AppStrings.enterOtp.tr,
            titleText: AppStrings.enterOtp.tr,
          ),
        ));
  }

  AppTextField emailTextfield() {
    return AppTextField(
      textEditingController: controller.emailCtrl,
      hintText: AppStrings.emailHint.tr,
      titleText: AppStrings.email.tr,
    );
  }

  Center headerText() {
    return Center(
      child: Text(
        AppStrings.forgotPassword.tr,
        style: const TextStyle(
          fontSize: 22,
          fontWeight: FontWeight.w600,
          color: AppColors.black,
        ),
      ),
    );
  }

  bool validateEmail() {
    if (controller.emailCtrl.text.isEmpty) {
      Helpers.showSnackBar(AppStrings.enterEmail.tr);
      return false;
    }
    return true;
  }

  bool validateOtp() {
    if (controller.otpCtrl.text.isEmpty) {
      Helpers.showSnackBar(AppStrings.enteryourOtp.tr);
      return false;
    }
    return true;
  }
}
