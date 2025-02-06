import 'package:vfoods/core/helpers/exports.dart';
import 'package:vfoods/features/auth/view/set_new_password.dart';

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
              const AppTextField(
                hintText: AppStrings.emailHint,
                titleText: AppStrings.email,
              ),

              const SizedBox(
                height: 20,
              ),
              const AppTextField(
                hintText: AppStrings.enterOtp,
                titleText: AppStrings.enterOtp,
              ),
              const SizedBox(
                height: 20,
              ),
              PrimaryButton(
                onPressed: () {
                  Get.to(() => const SetNewPasswordScreen());
                },
                text: AppStrings.submit,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
