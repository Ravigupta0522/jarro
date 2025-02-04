import 'package:vfoods/core/common/theme/textstyle.dart';
import 'package:vfoods/core/common/widgets/buttons.dart';
import 'package:vfoods/core/common/widgets/textfield.dart';
import 'package:vfoods/core/helpers/app_strings.dart';
import 'package:vfoods/core/helpers/exports.dart';
import 'package:vfoods/gen/assets.gen.dart';

class LoginWidget extends GetWidget<AuthController> {
  const LoginWidget({super.key});

  @override
  Widget build(BuildContext context) {
    print("object");
    return Expanded(
      child: SizedBox(
        height: Helpers.height,
        child: ListView(
          children: [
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
            const Align(
                alignment: Alignment.centerRight,
                child: Text(
                  AppStrings.forgotPassword,
                  style: f16SemiBoldLink,
                )),
            const SizedBox(
              height: 30,
            ),
            PrimaryButton(
              onPressed: () {},
              text: AppStrings.signIn,
            ),
          ],
        ),
      ),
    );
  }
}
