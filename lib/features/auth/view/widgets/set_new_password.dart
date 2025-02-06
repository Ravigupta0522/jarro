import 'package:vfoods/core/helpers/exports.dart';
import 'package:vfoods/features/auth/view/login.dart';

class SetNewPasswordWidget extends GetWidget<AuthController> {
  const SetNewPasswordWidget({super.key});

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
                  AppStrings.setNewPassword,
                  style: f22SemiboldBlack,
                ),
              ),
              Assets.svg.setNewPassword.svg(height: 300),
              const AppTextField(
                hintText: AppStrings.password,
                titleText: AppStrings.newPassword,
              ),
              const SizedBox(
                height: 20,
              ),
              const AppTextField(
                hintText: AppStrings.confirmPassword,
                titleText: AppStrings.confirmPassword,
              ),
              const SizedBox(
                height: 20,
              ),
              PrimaryButton(
                onPressed: () {
                  Get.offAll(() => const LoginScreen());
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
