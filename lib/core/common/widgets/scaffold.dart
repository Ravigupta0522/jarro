import 'package:vfoods/core/common/widgets/top_appbar_widgets/user_top_bar.dart';
import 'package:vfoods/core/helpers/exports.dart';

class AppScaffold extends StatelessWidget {
  const AppScaffold({
    super.key,
    this.appBar,
    required this.body,
    this.drawer,
    this.backgroundColor,
    this.floatingActionButton,
    this.bottomNavigationBar,
    this.leftSideWidget,
    this.isUserApp = false,
    this.isShowAppBar = true,
  });
  final PreferredSizeWidget? appBar;
  final Widget body;
  final Widget? leftSideWidget;
  final Widget? drawer;
  final Color? backgroundColor;
  final Widget? floatingActionButton;
  final Widget? bottomNavigationBar;
  final bool isShowAppBar;
  final bool isUserApp;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: appBar ??
          (Helpers.isMobile && isShowAppBar
              ? AppBar(
                  title: isUserApp
                      ? const UserHeaderWidget()
                      : const AdminHeaderWidget(),
                )
              : null),
      drawer:
          Helpers.isMobile && Get.find<DashboardController>().prmData == null
              ? drawer ??
                  (const Drawer(
                    child: LeftMenuDrawer(),
                  ))
              : null,
      backgroundColor: backgroundColor,
      body: GestureDetector(
        onTap: () => Helpers.hideKeyboard(),
        child: Row(
          children: [
            (Helpers.isDesktop)
                ? leftSideWidget ?? const LeftMenuDrawer()
                : const SizedBox.shrink(),
            Expanded(child: body),
          ],
        ),
      ),
      floatingActionButton: floatingActionButton,
      bottomNavigationBar: bottomNavigationBar,
    );
  }
}
