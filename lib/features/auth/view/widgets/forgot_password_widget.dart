import 'package:vfoods/core/helpers/exports.dart';

class ForgotPasswordWidget extends GetWidget<AuthController> {
  const ForgotPasswordWidget({super.key});

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          const SizedBox(
            height: 20,
          ),
          const Center(
            child: Text(
              AppStrings.forgotPassword,
              style: f22SemiboldBlack,
            ),
          ),
          Assets.svg.forgotPasswordAmico.svg(height: 300),
          AppTextField(
            textEditingController: controller.emailCtrl,
            hintText: AppStrings.emailHint,
            titleText: AppStrings.email,
          ),
          const SizedBox(
            height: 20,
          ),
          Obx(() => Visibility(
                visible: controller.otpResponse() != null,
                child: AppTextField(
                  textEditingController: controller.otpCtrl,
                  hintText: AppStrings.enterOtp,
                  titleText: AppStrings.enterOtp,
                ),
              )),
          const SizedBox(
            height: 20,
          ),
          Obx(() => PrimaryButton(
                onPressed: () {
                  if (controller.otpResponse() == null) {
                    if (validateEmail()) controller.sendForgetOtp();
                  } else {
                    if (validateOtp()) controller.verifyOtp();
                  }
                },
                text: controller.otpResponse() == null
                    ? AppStrings.sendOtp
                    : AppStrings.verifyOtp,
              )),
        ],
      ),
    );
  }

  bool validateEmail() {
    if (controller.emailCtrl.text.isEmpty) {
      Helpers.showSnackBar(AppStrings.enterEmail);
      return false;
    }
    return true;
  }

  bool validateOtp() {
    if (controller.otpCtrl.text.isEmpty) {
      Helpers.showSnackBar(AppStrings.enteryourOtp);
      return false;
    }
    return true;
  }
}
