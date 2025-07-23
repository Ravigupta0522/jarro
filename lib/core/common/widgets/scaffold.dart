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
    this.isUserApp = false,
    this.isShowAppBar = true,
  });
  final PreferredSizeWidget? appBar;
  final Widget body;
  final Widget? leftSideWidget;
  final Widget? drawer;
  final Color? backgroundColor;
  final Widget? floatingActionButton;
  final bool isShowAppBar;
  final bool isUserApp;

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: Scaffold(
        appBar: appBar ??
            (Helpers.isMobile && isShowAppBar && !isUserApp
                ? AppBar(
                    title: const TopHeaderWidget(),
                  )
                : isUserApp
                    ? AppBar()
                    : null),
        drawer: Helpers.isMobile
            ? drawer ??
                (!isUserApp
                    ? const Drawer(
                        child: LeftMenuDrawer(),
                      )
                    : null)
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
