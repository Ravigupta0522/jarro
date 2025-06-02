import 'package:vfoods/core/helpers/exports.dart';

class AppScaffold extends StatelessWidget {
  const AppScaffold({
    super.key,
    this.appBar,
    required this.body,
    this.drawer,
    this.backgroundColor,
    this.floatingActionButton,
    this.leftSideWidget,
    this.isShowAppBar = true,
  });
  final PreferredSizeWidget? appBar;
  final Widget body;
  final Widget? leftSideWidget;
  final Widget? drawer;
  final Color? backgroundColor;
  final Widget? floatingActionButton;
  final bool isShowAppBar;

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: Scaffold(
        appBar: Helpers.isMobile && isShowAppBar
            ? AppBar(
                title: const TopHeaderWidget(),
              )
            : null,
        drawer: Helpers.isMobile
            ? drawer ??
                const Drawer(
                  child: LeftMenuDrawer(),
                )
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
      ),
    );
  }
}
