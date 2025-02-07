import 'package:vfoods/core/helpers/exports.dart';
import 'package:vfoods/features/dashboard/dashboard_controller.dart';
import 'package:vfoods/features/dashboard/views/dashboard.dart';
import 'package:vfoods/features/auth/view/forgot_password.dart';

class LoginWidget extends GetWidget<AuthController> {
  const LoginWidget({super.key});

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
                AppStrings.welcomeSignin,
                style: f22SemiboldBlack,
              ),
            ),
            Assets.svg.loginGirl.svg(height: 300),
            const AppTextField(
              hintText: AppStrings.userName,
              titleText: AppStrings.userName,
            ),
            const SizedBox(
              height: 10,
            ),
            const AppTextField(
              hintText: AppStrings.password,
              titleText: AppStrings.password,
              isObscureText: true,
              suffixIcon: Icons.visibility_off_outlined,
            ),
            const SizedBox(
              height: 10,
            ),
            Align(
                alignment: Alignment.centerRight,
                child: TextButton(
                  onPressed: () => Get.to(() => const ForgotPasswordScreen()),
                  child: const Text(
                    AppStrings.forgotPassword,
                    style: f16SemiBoldLink,
                  ),
                )),
            const SizedBox(
              height: 30,
            ),
            PrimaryButton(
              onPressed: () {
                Get.to(() => const DashboardScreen(),
                    binding: BindingsBuilder.put(
                      () => DashboardController(),
                    ));
              },
              text: AppStrings.signIn,
            ),
          ],
        ),
      ),
    );
  }
}
