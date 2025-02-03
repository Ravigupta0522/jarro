import 'package:vfoods/core/helpers/app_helpers.dart';
import 'package:vfoods/core/helpers/exports.dart';
import 'package:vfoods/features/auth/view/widgets/left_login_banner.dart';
import 'package:vfoods/features/auth/view/widgets/login_widget.dart';

class LoginScreen extends GetView<AuthController> {
  const LoginScreen({super.key});

  @override
  Widget build(BuildContext context) {
    print(Get.width);
    return AppScaffold(
      // appBar: Helpers.isMobile ? AppBar() : null,
      // drawer: Helpers.isMobile ? Drawer() : null,
      body: LayoutBuilder(
        builder: (context, constraints) {
          return ListView(
            children: [
              Row(
                children: [
                  if (Helpers.isDesktop) // Desktop
                    const LeftLoginBanner(),
                  const LoginWidget(),
                ],
              ),
            ],
          );
        },
      ),
    );
  }
}
