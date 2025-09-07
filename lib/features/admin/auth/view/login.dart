import 'package:vfoods/features/admin/auth/view/widgets/left_login_banner.dart';
import 'package:vfoods/features/admin/auth/view/widgets/login_widget.dart';
import '../../../../core/helpers/exports.dart';

class LoginScreen extends GetView<AuthController> {
  const LoginScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return AppScaffold(
      isShowAppBar: false,
      leftSideWidget: const LeftLoginBanner(),
      body: LayoutBuilder(
        builder: (context, constraints) {
          return const LoginContent();
        },
      ),
    );
  }
}
