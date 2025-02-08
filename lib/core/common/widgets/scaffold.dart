import 'package:vfoods/core/helpers/exports.dart';
import 'package:vfoods/features/dashboard/views/widgets/left_menu_drawer.dart';

class AppScaffold extends StatelessWidget {
  const AppScaffold(
      {super.key, this.appBar, this.body, this.drawer, this.backgroundColor});
  final PreferredSizeWidget? appBar;
  final Widget? body;
  final Widget? drawer;
  final Color? backgroundColor;

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: Scaffold(
        appBar: (Helpers.isMobile ? appBar : null),
        drawer: Helpers.isMobile
            ? drawer ??
                const Drawer(
                  child: LeftMenuDrawer(),
                )
            : null,
        backgroundColor: backgroundColor,
        body: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
          child: body,
        ),
      ),
    );
  }
}
