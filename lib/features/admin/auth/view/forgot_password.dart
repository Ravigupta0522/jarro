import 'package:vfoods/features/admin/auth/view/widgets/forgot_password_widget.dart';
import 'package:vfoods/features/admin/auth/view/widgets/left_forgot_pass_banner.dart';

import '../../../../core/helpers/exports.dart';

class ForgotPasswordScreen extends GetView<AuthController> {
  const ForgotPasswordScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return AppScaffold(
      isShowAppBar: false,
      leftSideWidget: const LeftForgotPasswordBanner(),
      body: LayoutBuilder(
        builder: (context, constraints) {
          return const ForgotPasswordWidget();
        },
      ),
    );
  }
}
