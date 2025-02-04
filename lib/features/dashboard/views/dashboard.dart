import 'package:vfoods/core/common/theme/colors.dart';
import 'package:vfoods/features/auth/view/widgets/left_login_banner.dart';
import 'package:vfoods/features/auth/view/widgets/login_widget.dart';
import 'package:vfoods/features/dashboard/views/widgets/left_menu_drawer.dart';
import 'package:vfoods/features/dashboard/views/widgets/dashboard_widget.dart';

import '../../../core/helpers/exports.dart';

class DashboardScreen extends GetView<AuthController> {
  const DashboardScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return AppScaffold(
      // appBar: Helpers.isMobile
      //     ? AppBar(
      //         title:
      //       )
      //     : null,
      // drawer: Helpers.isMobile
      //     ? const Drawer(
      //         child: LeftLoginBanner(),
      //       )
      //     : null,
      body: LayoutBuilder(
        builder: (context, constraints) {
          return Row(
            children: [
              if (Helpers.isDesktop) const LeftMenuDrawer(),
              const DashboardWidget(),
            ],
          );
        },
      ),
    );
  }
}
