import 'package:vfoods/core/helpers/exports.dart';

class ForgotPasswordWidget extends GetWidget<AuthController> {
  const ForgotPasswordWidget({super.key});

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Align(
        alignment: Alignment.bottomCenter,
        child: SizedBox(
          height: Helpers.height,
          child: ListView(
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
              AppTextField(
                textEditingController: controller.otpCtrl,
                hintText: AppStrings.enterOtp,
                titleText: AppStrings.enterOtp,
              ),
              const SizedBox(
                height: 20,
              ),
              PrimaryButton(
                onPressed: () {
                  controller.sendForgetOtp2();
                },
                text: AppStrings.submit,
              ),
              verticalSpace20,
              PrimaryButton(
                onPressed: () {
                  controller.verifyOtp();
                },
                text: AppStrings.verifyOtp,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
