import 'package:vfoods/core/helpers/exports.dart';
import 'package:vfoods/features/auth/view/forgot_password.dart';

class LoginContent extends GetWidget<AuthController> {
  const LoginContent({super.key});

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: Helpers.height,
      child: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          const SizedBox(
            height: 20,
          ),
          titleText(),
          Assets.svg.loginGirl.svg(height: 300),
          userName(),
          const SizedBox(
            height: 10,
          ),
          password(),
          const SizedBox(
            height: 10,
          ),
          forgotPassword(),
          const SizedBox(
            height: 30,
          ),
          signInButton(),
        ],
      ),
    );
  }

  PrimaryButton signInButton() {
    return PrimaryButton(
      onPressed: onPressed,
      text: AppStrings.signIn,
    );
  }

  Align forgotPassword() {
    return Align(
        alignment: Alignment.centerRight,
        child: TextButton(
          onPressed: () => Get.to(() => const ForgotPasswordScreen()),
          child: const Text(
            AppStrings.forgotPassword,
            style: f16SemiBoldLink,
          ),
        ));
  }

  Obx password() {
    return Obx(() => AppTextField(
          textEditingController: controller.passwordCtrl,
          hintText: AppStrings.password,
          titleText: AppStrings.password,
          isObscureText: true,
          suffixIcon: controller.isPasswordVisible()
              ? Icons.visibility_off_outlined
              : Icons.visibility_sharp,
          onSuffixIconPressed: controller.isPasswordVisible.toggle,
          textInputAction: TextInputAction.done,
          onEditComplete: onPressed,
        ));
  }

  AppTextField userName() {
    return AppTextField(
      textEditingController: controller.userNameCtrl,
      hintText: AppStrings.userName,
      titleText: AppStrings.userName,
      autoFocus: true,
      textInputAction: TextInputAction.next,
    );
  }

  Center titleText() {
    return const Center(
      child: Text(
        AppStrings.welcomeSignin,
        style: f22SemiboldBlack,
      ),
    );
  }

  void onPressed() {
    if (validate()) {
      controller.onSigninTap();
    }
  }

  bool validate() {
    if (controller.userNameCtrl.text.trim().isEmpty) {
      Helpers.showSnackBar(AppStrings.enterUsername);
      return false;
    }
    if (controller.passwordCtrl.text.trim().isEmpty) {
      Helpers.showSnackBar(AppStrings.enterPassword);
      return false;
    }
    if (controller.passwordCtrl.text.trim().length < 6) {
      Helpers.showSnackBar(AppStrings.passwordLengthError);
      return false;
    }

    return true;
  }
}
