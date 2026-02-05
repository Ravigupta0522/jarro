import 'package:vfoods/core/helpers/exports.dart';
import 'package:vfoods/features/admin/auth/view/forgot_password.dart';

class LoginContent extends GetWidget<AuthController> {
  const LoginContent({super.key});

  @override
  Widget build(BuildContext context) {
    return Container(
      height: Helpers.height,
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            Colors.white,
            Colors.teal.shade50.withOpacity(0.3),
          ],
        ),
      ),
      child: Stack(
        children: [
          // Decorative circles in background
          Positioned(
            top: -50,
            left: -50,
            child: Container(
              width: 150,
              height: 150,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: Colors.teal.withOpacity(0.1),
              ),
            ),
          ),
          Positioned(
            top: 50,
            right: -80,
            child: Container(
              width: 200,
              height: 200,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: Colors.orange.shade300.withOpacity(0.15),
              ),
            ),
          ),
          Positioned(
            bottom: -100,
            left: -80,
            child: Container(
              width: 250,
              height: 250,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: Colors.pink.shade200.withOpacity(0.12),
              ),
            ),
          ),
          Positioned(
            bottom: 100,
            right: -100,
            child: Container(
              width: 280,
              height: 280,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: Colors.orange.shade200.withOpacity(0.15),
              ),
            ),
          ),
          // Small decorative dots
          Positioned(
            top: 250,
            left: 40,
            child: Container(
              width: 8,
              height: 8,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: Colors.teal.shade400,
              ),
            ),
          ),
          Positioned(
            bottom: 300,
            right: 60,
            child: Container(
              width: 6,
              height: 6,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: Colors.orange.shade400,
              ),
            ),
          ),
          // Main content
          Center(
            child: SingleChildScrollView(
              padding: const EdgeInsets.symmetric(horizontal: 40, vertical: 30),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  // Logo/Avatar section
                  buildLogoSection(),
                  buildTitleSection(),
                  verticalSpace15,
                  buildUserNameField(),
                  verticalSpace15,
                  buildPasswordField(),
                  verticalSpace15,
                  buildRememberForgotRow(),
                  verticalSpace30,
                  buildSignInButton(),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget buildLogoSection() {
    return Center(
      child: Image.asset(
        Assets.icons.cheaf.path,
        width: 220,
        height: 220,
      ),
    );
  }

  Widget buildTitleSection() {
    return Column(
      children: [
        Text(
          AppStrings.signIn,
          style: TextStyle(
            fontSize: 32,
            fontWeight: FontWeight.bold,
            color: Colors.teal.shade800,
            letterSpacing: 0.5,
          ),
        ),
        verticalSpace8,
        Text(
          'Manage your restaurant smartly with\nJarro Admin Panel',
          textAlign: TextAlign.center,
          style: TextStyle(
            fontSize: 14,
            color: Colors.grey.shade600,
            height: 1.5,
          ),
        ),
      ],
    );
  }

  Widget buildUserNameField() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.only(left: 4, bottom: 8),
          child: Text(
            AppStrings.userName,
            style: TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.w600,
              color: Colors.grey.shade700,
            ),
          ),
        ),
        Container(
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: Colors.teal.shade200, width: 1.5),
            boxShadow: [
              BoxShadow(
                color: Colors.teal.shade100.withOpacity(0.3),
                blurRadius: 8,
                offset: const Offset(0, 2),
              ),
            ],
          ),
          child: TextField(
            controller: controller.userNameCtrl,
            autofocus: true,
            textInputAction: TextInputAction.next,
            style: TextStyle(
              fontSize: 15,
              color: Colors.grey.shade800,
            ),
            decoration: InputDecoration(
              hintText: 'Enter your username',
              hintStyle: TextStyle(
                color: Colors.grey.shade400,
                fontSize: 14,
              ),
              prefixIcon: Icon(
                Icons.person_outline,
                color: Colors.teal.shade600,
              ),
              border: InputBorder.none,
              contentPadding: const EdgeInsets.symmetric(
                horizontal: 20,
                vertical: 18,
              ),
            ),
          ),
        ),
      ],
    );
  }

  Widget buildPasswordField() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.only(left: 4, bottom: 8),
          child: Text(
            AppStrings.password,
            style: TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.w600,
              color: Colors.grey.shade700,
            ),
          ),
        ),
        Obx(
          () => Container(
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: Colors.teal.shade200, width: 1.5),
              boxShadow: [
                BoxShadow(
                  color: Colors.teal.shade100.withOpacity(0.3),
                  blurRadius: 8,
                  offset: const Offset(0, 2),
                ),
              ],
            ),
            child: TextField(
              controller: controller.passwordCtrl,
              obscureText: !controller.isPasswordVisible(),
              textInputAction: TextInputAction.done,
              onEditingComplete: onPressed,
              style: TextStyle(
                fontSize: 15,
                color: Colors.grey.shade800,
              ),
              decoration: InputDecoration(
                hintText: 'Enter your password',
                hintStyle: TextStyle(
                  color: Colors.grey.shade400,
                  fontSize: 14,
                ),
                prefixIcon: Icon(
                  Icons.lock_outline,
                  color: Colors.teal.shade600,
                ),
                suffixIcon: IconButton(
                  icon: Icon(
                    controller.isPasswordVisible()
                        ? Icons.visibility_outlined
                        : Icons.visibility_off_outlined,
                    color: Colors.teal.shade600,
                  ),
                  onPressed: controller.isPasswordVisible.toggle,
                ),
                border: InputBorder.none,
                contentPadding: const EdgeInsets.symmetric(
                  horizontal: 20,
                  vertical: 18,
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }

  Widget buildRememberForgotRow() {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Obx(
          () => Row(
            children: [
              SizedBox(
                width: 20,
                height: 20,
                child: Checkbox(
                  value: controller.rememberMe.value,
                  onChanged: (value) {
                    controller.rememberMe.value = value ?? false;
                  },
                  activeColor: Colors.teal.shade700,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(4),
                  ),
                ),
              ),
              horizontalSpace8,
              Text(
                AppStrings.rememberMe,
                style: TextStyle(
                  fontSize: 13,
                  color: Colors.grey.shade700,
                ),
              ),
            ],
          ),
        ),
        TextButton(
          onPressed: () => Get.to(() => const ForgotPasswordScreen()),
          style: TextButton.styleFrom(
            padding: EdgeInsets.zero,
            minimumSize: Size.zero,
            tapTargetSize: MaterialTapTargetSize.shrinkWrap,
          ),
          child: Text(
            AppStrings.forgotPassword,
            style: TextStyle(
              fontSize: 13,
              color: Colors.teal.shade700,
              fontWeight: FontWeight.w600,
            ),
          ),
        ),
      ],
    );
  }

  Widget buildSignInButton() {
    return Container(
      width: double.infinity,
      height: 56,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(12),
        gradient: LinearGradient(
          colors: [
            Colors.teal.shade700,
            Colors.teal.shade600,
          ],
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.teal.shade300.withOpacity(0.5),
            blurRadius: 12,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: onPressed,
          borderRadius: BorderRadius.circular(12),
          child: const Center(
            child: Text(
              AppStrings.signIn,
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.bold,
                color: Colors.white,
                letterSpacing: 0.5,
              ),
            ),
          ),
        ),
      ),
    );
  }

  void onPressed() {
    if (validate()) {
      controller.signIn();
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
