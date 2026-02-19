import 'package:vfoods/core/helpers/exports.dart';
import 'package:vfoods/features/admin/auth/view/forgot_password.dart';

class LoginContent extends GetWidget<AuthController> {
  const LoginContent({super.key});

  @override
  Widget build(BuildContext context) {
    bool isMobile = Helpers.isMobile;
    return Container(
      height: double.infinity,
      decoration: const BoxDecoration(
        color: AppColors.background,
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
                color: AppColors.primary.withOpacity(0.05),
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
                color: AppColors.accentOrange.withOpacity(0.05),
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
                color: AppColors.brandPurple.withOpacity(0.05),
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
                color: AppColors.amber500.withOpacity(0.05),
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
              decoration: const BoxDecoration(
                shape: BoxShape.circle,
                color: AppColors.primary,
              ),
            ),
          ),
          Positioned(
            bottom: 300,
            right: 60,
            child: Container(
              width: 6,
              height: 6,
              decoration: const BoxDecoration(
                shape: BoxShape.circle,
                color: AppColors.accentOrange,
              ),
            ),
          ),
          // Main content
          Center(
            child: SingleChildScrollView(
              keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
              padding: EdgeInsets.only(
                left: 40,
                right: 40,
                top: isMobile ? 10 : 30,
                bottom: (isMobile ? 10 : 30) +
                    MediaQuery.of(context).viewInsets.bottom,
              ),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  // Logo/Avatar section
                  buildLogoSection(isMobile),
                  buildTitleSection(isMobile),
                  SizedBox(height: isMobile ? 10 : 20),
                  buildUserNameField(),
                  SizedBox(height: isMobile ? 10 : 15),
                  buildPasswordField(),
                  SizedBox(height: isMobile ? 10 : 15),
                  buildRememberForgotRow(),
                  SizedBox(height: isMobile ? 20 : 30),
                  buildSignInButton(),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget buildLogoSection(bool isMobile) {
    return Center(
      child: Image.asset(
        Assets.icons.cheaf.path,
        width: isMobile ? 140 : 220,
        height: isMobile ? 140 : 220,
      ),
    );
  }

  Widget buildTitleSection(bool isMobile) {
    return Column(
      children: [
        Text(
          AppStrings.signIn,
          style: (isMobile ? f24BoldBlack : f32BoldBlack).copyWith(
            color: AppColors.primary,
            letterSpacing: 0.5,
          ),
        ),
        verticalSpace8,
        Text(
          'Manage your restaurant smartly with\nJarro Admin Panel',
          textAlign: TextAlign.center,
          style: f14RegularGrey.copyWith(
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
            style: f14BoldBlack.copyWith(
              color: AppColors.textSecondary,
            ),
          ),
        ),
        Container(
          decoration: BoxDecoration(
            color: AppColors.white,
            borderRadius:
                BorderRadius.circular(10), // Standard: 10px from guide
            border: Border.all(
              color: AppColors.border,
              width: 1,
            ),
            boxShadow: [
              BoxShadow(
                color: AppColors.black.withOpacity(0.02),
                blurRadius: 4,
                offset: const Offset(0, 2),
              )
            ],
          ),
          child: TextField(
            controller: controller.userNameCtrl,
            autofocus: true,
            textInputAction: TextInputAction.next,
            style: f15RegularBlack,
            decoration: InputDecoration(
              hintText: 'Enter your username',
              hintStyle: f14RegularGrey.copyWith(color: AppColors.grey400),
              prefixIcon: const Icon(
                Icons.person_outline,
                color: AppColors.primary,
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
            style: f14BoldBlack.copyWith(
              color: AppColors.textSecondary,
            ),
          ),
        ),
        Obx(
          () => Container(
            decoration: BoxDecoration(
              color: AppColors.white,
              borderRadius:
                  BorderRadius.circular(10), // Standard: 10px from guide
              border: Border.all(
                color: AppColors.border,
                width: 1,
              ),
              boxShadow: [
                BoxShadow(
                  color: AppColors.black.withOpacity(0.02),
                  blurRadius: 4,
                  offset: const Offset(0, 2),
                )
              ],
            ),
            child: TextField(
              controller: controller.passwordCtrl,
              obscureText: !controller.isPasswordVisible(),
              textInputAction: TextInputAction.done,
              onEditingComplete: onPressed,
              style: f15RegularBlack,
              decoration: InputDecoration(
                hintText: 'Enter your password',
                hintStyle: f14RegularGrey.copyWith(color: AppColors.grey400),
                prefixIcon: const Icon(
                  Icons.lock_outline,
                  color: AppColors.primary,
                ),
                suffixIcon: IconButton(
                  icon: Icon(
                    controller.isPasswordVisible()
                        ? Icons.visibility_outlined
                        : Icons.visibility_off_outlined,
                    color: AppColors.textSecondary,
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
                  activeColor: AppColors.primary,
                  side: const BorderSide(color: AppColors.border, width: 1.5),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(4),
                  ),
                ),
              ),
              horizontalSpace8,
              Text(
                AppStrings.rememberMe,
                style: f13RegularGrey.copyWith(
                  color: AppColors.textSecondary,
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
            foregroundColor: AppColors.primary,
          ),
          child: Text(
            AppStrings.forgotPassword,
            style: f13BoldBlack.copyWith(
              color: AppColors.primary,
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
            AppColors.primary,
            AppColors.primary.withOpacity(0.9),
          ],
        ),
        boxShadow: [
          BoxShadow(
            color: AppColors.primary.withOpacity(0.3),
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
          child: Center(
            child: Text(
              AppStrings.signIn,
              style: f16BoldWhite.copyWith(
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
