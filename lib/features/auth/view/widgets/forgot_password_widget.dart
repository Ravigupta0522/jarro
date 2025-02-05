import 'package:vfoods/core/helpers/exports.dart';

class ForgotPasswordWidget extends GetWidget<AuthController> {
  const ForgotPasswordWidget({super.key});

  @override
  Widget build(BuildContext context) {
    return Expanded(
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
            const SizedBox(
              height: 20,
            ),
            // Assets.svg.loginGirl.svg(height: 300),
            const AppTextField(
              hintText: AppStrings.emailHint,
              titleText: AppStrings.email,
            ),

            const SizedBox(
              height: 30,
            ),
            PrimaryButton(
              onPressed: () {},
              text: AppStrings.sendOtp,
            ),
            const SizedBox(
              height: 20,
            ),
            const AppTextField(
              hintText: AppStrings.enterOtp,
              titleText: AppStrings.enterOtp,
            ),
            const SizedBox(
              height: 30,
            ),
            PrimaryButton(
              onPressed: () {},
              text: AppStrings.otpSubmit,
            ),
          ],
        ),
      ),
    );
  }
}
