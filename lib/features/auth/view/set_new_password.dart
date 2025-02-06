import 'package:vfoods/features/auth/view/widgets/left_forgot_pass_banner.dart';
import 'package:vfoods/features/auth/view/widgets/set_new_password.dart';
import '../../../core/helpers/exports.dart';

class SetNewPasswordScreen extends GetView<AuthController> {
  const SetNewPasswordScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return AppScaffold(
      body: LayoutBuilder(
        builder: (context, constraints) {
          return Row(
            children: [
              if (Helpers.isDesktop) const LeftForgotPasswordBanner(),
              const SetNewPasswordWidget(),
            ],
          );
        },
      ),
    );
  }
}
