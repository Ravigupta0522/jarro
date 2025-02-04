import 'package:vfoods/features/auth/view/widgets/left_login_banner.dart';
import 'package:vfoods/features/auth/view/widgets/login_widget.dart';

import '../../../core/helpers/exports.dart';

class LoginScreen extends GetView<AuthController> {
  const LoginScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return AppScaffold(
      // appBar: Helpers.isMobile ? AppBar() : null,
      // drawer: Helpers.isMobile
      //     ? const Drawer(
      //         child: LeftLoginBanner(),
      //       )
      //     : null,
      body: LayoutBuilder(
        builder: (context, constraints) {
          return ListView(
            children: [
              Row(
                children: [
                  if (Helpers.isDesktop) const LeftLoginBanner(),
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
