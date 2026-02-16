import 'package:vfoods/core/common/widgets/top_appbar_widgets/user_appbar.dart';
import 'package:vfoods/core/helpers/exports.dart';

// ignore: must_be_immutable
class AppScaffold extends StatelessWidget {
  AppScaffold({
    super.key,
    this.appBar,
    required this.body,
    this.drawer,
    this.backgroundColor,
    this.floatingActionButton,
    this.bottomNavigationBar,
    this.leftSideWidget,
    this.isShowAppBar = true,
    this.isUserApp = false,
  });
  final PreferredSizeWidget? appBar;
  final Widget body;
  final Widget? leftSideWidget;
  final Widget? drawer;
  final Color? backgroundColor;
  final Widget? floatingActionButton;
  final Widget? bottomNavigationBar;
  final bool isShowAppBar;
  bool isUserApp = false;

  @override
  Widget build(BuildContext context) {
    isUserApp = Get.find<DashboardController>().prmData != null;
    final currentRoute = Get.currentRoute.split('?').first;

    final isMainRoute = AppConstants.mainRoutes.any((route) {
      return currentRoute == route ||
          currentRoute.contains(route) ||
          (route != '/' && route != '/home' && currentRoute.endsWith(route));
    });

    return LayoutBuilder(
      builder: (context, constraints) {
        // Calculate responsive breakpoints based on actual screen width
        final isMobile = constraints.maxWidth < 700;
        final isDesktop = constraints.maxWidth >= 700;

        return Scaffold(
          resizeToAvoidBottomInset: false,
          appBar: appBar ??
              (isMobile && isShowAppBar
                  ? AppBar(
                      backgroundColor: AppColors.white,
                      surfaceTintColor: Colors.transparent,
                      elevation: 2,
                      shadowColor: Colors.black.withOpacity(0.1),
                      iconTheme: const IconThemeData(color: AppColors.primary),
                      automaticallyImplyLeading: isUserApp || !isMainRoute,
                      leading: (!isUserApp && isMainRoute)
                          ? Builder(
                              builder: (context) => IconButton(
                                icon: const Icon(Icons.menu),
                                onPressed: () =>
                                    Scaffold.of(context).openDrawer(),
                              ),
                            )
                          : null,
                      title: isUserApp
                          ? const UserHeaderWidget()
                          : AdminHeaderWidget(
                              isMobile: true,
                              showBackButton: !isMainRoute,
                            ),
                    )
                  : null),
          drawer: !isUserApp
              ? (drawer ??
                  const SizedBox(
                    width: 230,
                    child: Drawer(
                      child: LeftMenuDrawer(),
                    ),
                  ))
              : null,
          backgroundColor: backgroundColor,
          body: NotificationListener<ScrollNotification>(
            onNotification: (scrollNotification) {
              // Hide keyboard when user starts scrolling
              if (scrollNotification is ScrollStartNotification) {
                Helpers.hideKeyboard();
              }
              return false;
            },
            child: SafeArea(
              child: GestureDetector(
                onTap: () => Helpers.hideKeyboard(),
                child: Row(
                  children: [
                    (isDesktop && !isUserApp)
                        ? leftSideWidget ?? const LeftMenuDrawer()
                        : const SizedBox.shrink(),
                    Expanded(child: body),
                  ],
                ),
              ),
            ),
          ),
          floatingActionButton: floatingActionButton,
          bottomNavigationBar: bottomNavigationBar,
        );
      },
    );
  }
}
