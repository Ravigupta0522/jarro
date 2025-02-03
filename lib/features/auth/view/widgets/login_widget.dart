import 'package:vfoods/core/common/widgets/buttons.dart';
import 'package:vfoods/core/common/widgets/textfield.dart';
import 'package:vfoods/core/helpers/exports.dart';
import 'package:vfoods/gen/assets.gen.dart';

class LoginWidget extends GetWidget<AuthController> {
  const LoginWidget({super.key});

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Container(
        height: Get.height,
        padding: const EdgeInsets.all(20),
        child: ListView(
          children: [
            Assets.svg.loginGirl.svg(height: 300),
            const AppTextField(
              hintText: "Username",
              titleText: "Username",
            ),
            const SizedBox(
              height: 10,
            ),
            const AppTextField(
              hintText: "Password",
              titleText: "Password",
              isObscureText: true,
              suffixIcon: Icons.visibility_off_outlined,
            ),
            const SizedBox(
              height: 30,
            ),
            PrimaryButton(onPressed: () {}, text: "Text"),
          ],
        ),
      ),
    );
  }
}
