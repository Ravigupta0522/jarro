import 'package:vfoods/features/auth/view/widgets/forgot_password_widget.dart';
import 'package:vfoods/features/auth/view/widgets/left_forgot_pass_banner.dart';

import '../../../core/helpers/exports.dart';

class ForgotPasswordScreen extends GetView<AuthController> {
  const ForgotPasswordScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return AppScaffold(
      // leftSideWidget: null,
      body: LayoutBuilder(
        builder: (context, constraints) {
          return Row(
            children: [
              if (Helpers.isDesktop) const LeftForgotPasswordBanner(),
              const ForgotPasswordWidget(),
            ],
          );
        },
      ),
    );
  }
}
